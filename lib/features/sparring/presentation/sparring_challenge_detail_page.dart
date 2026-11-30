import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:flutter/material.dart';

import '../../../core/session/user_session.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/database/database.dart';
import '../models/sparring_challenge.dart';
import '../models/sparring_challenge_sample_data.dart';
import 'widgets/challenge_detail_card.dart';
import 'widgets/challenge_split_bill_card.dart';
import 'widgets/challenge_status_card.dart';

class SparringChallengeDetailPage extends StatefulWidget {
  const SparringChallengeDetailPage({
    super.key,
    this.challenge = SparringChallengeSampleData.pending,
  });

  final SparringChallengeDetails challenge;

  @override
  State<SparringChallengeDetailPage> createState() =>
      _SparringChallengeDetailPageState();
}

class _SparringChallengeDetailPageState
    extends State<SparringChallengeDetailPage> {
  static const _initialTimeRemaining = Duration(
    hours: 23,
    minutes: 39,
    seconds: 40,
  );
  static const _paymentMethods = ['QRIS', 'Virtual Account', 'E-Wallet'];

  late Duration _timeRemaining;
  Timer? _countdownTimer;
  UserSession? _session;
  int? _loadedUserId;
  Future<Booking?> _bookingFuture = Future<Booking?>.value();
  String _paymentMethod = _paymentMethods.first;
  bool _isPaidLocally = false;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _timeRemaining = _initialTimeRemaining;
    if (widget.challenge.status == SparringChallengeStatus.waitingForOpponent) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _timeRemaining == Duration.zero) {
          _countdownTimer?.cancel();
          return;
        }
        setState(() {
          _timeRemaining -= const Duration(seconds: 1);
        });
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = UserSessionScope.maybeOf(context);
    final userId = session?.currentUser?.id;
    if (!identical(session, _session) || userId != _loadedUserId) {
      _session = session;
      _loadedUserId = userId;
      _bookingFuture = session == null || userId == null
          ? Future<Booking?>.value()
          : _loadLatestBooking(session, userId);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Booking?>(
      future: _bookingFuture,
      builder: (context, snapshot) {
        final booking = snapshot.data;
        final user = _session?.currentUser;
        final isPaid = _isPaidLocally || _isPaidStatus(booking?.status ?? '');
        final challenge = _challengeFor(
          booking: booking,
          teamName: user?.teamName,
          isPaid: isPaid,
        );

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: const Text(
              'Status Tantangan',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'Bantuan',
                onPressed: _showHelp,
                icon: const Icon(Icons.help_outline, size: 20),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  child: Column(
                    children: [
                      if (isPaid)
                        const _PaidStatusCard()
                      else
                        ChallengeStatusCard(
                          challenge: challenge,
                          remainingTime: _formattedTimeRemaining,
                        ),
                      const SizedBox(height: 14),
                      _ChallengeMatchCard(challenge: challenge),
                      const SizedBox(height: 14),
                      ChallengeSplitBillCard(challenge: challenge),
                      const SizedBox(height: 14),
                      if (isPaid) ...[
                        _TicketCard(challenge: challenge),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () =>
                                _showTicketAndLineup(challenge, user),
                            icon: const Icon(
                              Icons.confirmation_number_outlined,
                            ),
                            label: const Text('Buka Tiket & Lineup'),
                          ),
                        ),
                      ] else ...[
                        _PaymentMethodCard(
                          selectedMethod: _paymentMethod,
                          onTap: _showPaymentMethods,
                        ),
                        const SizedBox(height: 14),
                        _PaymentConfirmationCard(
                          isConfirming: _isConfirming,
                          onConfirm: () => _confirmPayment(booking),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<Booking?> _loadLatestBooking(UserSession session, int userId) {
    return (session.database.select(session.database.bookings)
          ..where((booking) => booking.userId.equals(userId))
          ..orderBy([(booking) => OrderingTerm.desc(booking.createdAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  SparringChallengeDetails _challengeFor({
    required Booking? booking,
    required String? teamName,
    required bool isPaid,
  }) {
    final status = isPaid
        ? SparringChallengeStatus.accepted
        : widget.challenge.status;
    if (booking == null) {
      return SparringChallengeDetails(
        challengeId: widget.challenge.challengeId,
        challengerName: teamName ?? widget.challenge.challengerName,
        opponentName: widget.challenge.opponentName,
        opponentCaptain: widget.challenge.opponentCaptain,
        venue: widget.challenge.venue,
        floorType: widget.challenge.floorType,
        schedule: widget.challenge.schedule,
        durationHours: widget.challenge.durationHours,
        totalCost: widget.challenge.totalCost,
        challengerShare: widget.challenge.challengerShare,
        opponentShare: widget.challenge.opponentShare,
        status: status,
      );
    }

    final totalCost = booking.totalPrice;
    final teamShare = totalCost ~/ 2;
    return SparringChallengeDetails(
      challengeId: 'BKG-${booking.id.toString().padLeft(6, '0')}',
      challengerName: teamName ?? booking.teamName,
      opponentName: booking.opponentName,
      opponentCaptain: widget.challenge.opponentCaptain,
      venue: booking.venue,
      floorType: '',
      schedule: _formatSchedule(booking),
      durationHours: _bookingDuration(booking),
      totalCost: totalCost,
      challengerShare: teamShare,
      opponentShare: totalCost - teamShare,
      status: status,
    );
  }

  int _bookingDuration(Booking booking) {
    final start = _minutesAfterMidnight(booking.startTime);
    final end = _minutesAfterMidnight(booking.endTime);
    if (start == null || end == null) {
      return widget.challenge.durationHours;
    }
    final minutes = end > start ? end - start : end + 24 * 60 - start;
    return (minutes / 60).ceil();
  }

  int? _minutesAfterMidnight(String value) {
    final parts = value.split(':');
    if (parts.length != 2) {
      return null;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) {
      return null;
    }
    return hour * 60 + minute;
  }

  String _formatSchedule(Booking booking) {
    const weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final date = booking.bookingDate;
    return '${weekdays[date.weekday - 1]}, ${date.day} '
        '${months[date.month - 1]} ${date.year} • '
        '${booking.startTime} - ${booking.endTime} WIB';
  }

  bool _isPaidStatus(String status) {
    final normalizedStatus = status.trim().toLowerCase();
    return normalizedStatus == 'paid' || normalizedStatus == 'lunas';
  }

  String get _formattedTimeRemaining {
    final hours = _timeRemaining.inHours;
    final minutes = _timeRemaining.inMinutes.remainder(60);
    final seconds = _timeRemaining.inSeconds.remainder(60);
    return '${hours}j : ${minutes.toString().padLeft(2, '0')}m : '
        '${seconds.toString().padLeft(2, '0')}s';
  }

  Future<void> _showPaymentMethods() async {
    final selectedMethod = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Metode Pembayaran',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final method in _paymentMethods)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(method),
                  trailing: method == _paymentMethod
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(method),
                ),
            ],
          ),
        ),
      ),
    );
    if (selectedMethod != null && mounted) {
      setState(() => _paymentMethod = selectedMethod);
    }
  }

  Future<void> _confirmPayment(Booking? booking) async {
    if (_isConfirming) {
      return;
    }
    setState(() => _isConfirming = true);
    try {
      final session = _session;
      final userId = session?.currentUser?.id;
      if (booking != null && session != null && userId != null) {
        final updatedRows =
            await (session.database.update(session.database.bookings)
                  ..where((row) => row.id.equals(booking.id)))
                .write(const BookingsCompanion(status: Value('paid')));
        if (updatedRows != 1) {
          throw StateError('Status booking tidak berhasil diperbarui.');
        }
      }

      if (!mounted) {
        return;
      }
      setState(() => _isPaidLocally = true);
      _showMessage('Status pembayaran tersimpan. Tiket siap digunakan.');
    } catch (error, stackTrace) {
      if (mounted) {
        _showMessage('Pembayaran gagal diperbarui. Silakan coba lagi.');
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      if (mounted) {
        setState(() => _isConfirming = false);
      }
    }
  }

  Future<void> _showTicketAndLineup(
    SparringChallengeDetails challenge,
    User? user,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Tiket & Lineup',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              _TicketCard(challenge: challenge),
              const SizedBox(height: 12),
              Text(
                'Tim: ${user?.teamName ?? challenge.challengerName}',
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (user != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Kapten: ${user.captainName}',
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 8),
              const Text(
                'Atur susunan pemain melalui bagian Lineup di Beranda.',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showHelp() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status tantangan'),
        content: const Text(
          'Pembayaran dan status tiket dicatat di perangkat ini. '
          'Aplikasi belum memproses transfer secara langsung.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PaidStatusCard extends StatelessWidget {
  const _PaidStatusCard();

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.primary, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LUNAS / SIAP TANDING',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pembayaran telah dikonfirmasi. Simpan tiket untuk hari '
                  'pertandingan.',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChallengeMatchCard extends StatelessWidget {
  const _ChallengeMatchCard({required this.challenge});

  final SparringChallengeDetails challenge;

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'DUEL SPARRING 5V5',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(
                '#${challenge.challengeId}',
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.surfaceHigh),
          ),
          Row(
            children: [
              Expanded(
                child: _TeamSummary(
                  name: challenge.challengerName,
                  label: 'Penantang',
                  initials: _teamInitials(challenge.challengerName),
                  badge: 'KITA',
                  badgeColor: AppColors.primary,
                  badgeTextColor: AppColors.onPrimary,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'VS',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${challenge.durationHours} Jam',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _TeamSummary(
                  name: challenge.opponentName,
                  label: 'Lawan',
                  initials: _teamInitials(challenge.opponentName),
                  badge:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? 'WAIT'
                      : 'READY',
                  badgeColor:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? AppColors.warning
                      : AppColors.primary,
                  badgeTextColor: AppColors.background,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.stadium_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        challenge.venue,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (challenge.floorType.isNotEmpty)
                      Text(
                        ' • ${challenge.floorType}',
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.event_outlined,
                      color: AppColors.primary,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        challenge.schedule,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamSummary extends StatelessWidget {
  const _TeamSummary({
    required this.name,
    required this.label,
    required this.initials,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  final String name;
  final String label;
  final String initials;
  final String badge;
  final Color badgeColor;
  final Color badgeTextColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.surfaceHigh,
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primaryContainer,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -3,
                bottom: -1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: badgeTextColor,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({required this.selectedMethod, required this.onTap});

  final String selectedMethod;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ChallengeDetailCard(
          child: Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedMethod,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.expand_more, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentConfirmationCard extends StatelessWidget {
  const _PaymentConfirmationCard({
    required this.isConfirming,
    required this.onConfirm,
  });

  final bool isConfirming;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
                size: 19,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Konfirmasi Pembayaran',
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Konfirmasi pembayaran untuk menandai transaksi sebagai lunas.',
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: isConfirming ? null : onConfirm,
              icon: isConfirming
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline, size: 18),
              label: Text(
                isConfirming ? 'Menyimpan...' : 'Konfirmasi Sudah Bayar',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.challenge});

  final SparringChallengeDetails challenge;

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.primary,
              ),
              SizedBox(width: 8),
              Text(
                'E-TIKET BOOKING',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '#${challenge.challengeId}',
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${challenge.venue} • ${challenge.schedule}',
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Dibayar: ${_formatRupiah(challenge.challengerShare)}',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

String _teamInitials(String teamName) {
  final words = teamName.trim().split(RegExp(r'\s+'));
  final initials = words
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0].toUpperCase())
      .join();
  return initials.isEmpty ? 'FC' : initials;
}

String _formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[index]);
  }
  return 'Rp $buffer';
}
