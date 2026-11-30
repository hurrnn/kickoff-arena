import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show DriftWrappedException;

import '../../../core/theme/app_theme.dart';
import '../../../core/session/user_session.dart';
import '../../../core/utils/team_identity.dart';
import '../../../core/widgets/admin_notifications_popup.dart';
import '../../dashboard/presentation/widgets/dashboard_bottom_navigation.dart';
import '../../sparring/models/sparring_match.dart';
import '../../sparring/models/sparring_challenge_sample_data.dart';
import '../../sparring/presentation/sparring_challenge_detail_page.dart';
import '../../sparring/presentation/sparring_feed_page.dart';
import '../../team/presentation/team_profile_page.dart';
import '../models/booking_models.dart';
import 'widgets/booking_date_selector.dart';
import 'widgets/booking_summary_bar.dart';
import 'widgets/booking_time_slot_grid.dart';
import 'widgets/booking_top_bar.dart';
import 'widgets/sparring_opponent_card.dart';
import 'widgets/venue_information_card.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, this.openMatchMode = false});

  final bool openMatchMode;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late final List<BookingDate> _dates;
  final Set<String> _selectedSlots = {'19:00', '20:00'};
  int _selectedDateIndex = 0;
  SparringOpponent _selectedOpponent = BookingSampleData.opponents.first;
  bool _isSavingBooking = false;
  bool _publishToFeed = true;

  @override
  void initState() {
    super.initState();
    _dates = BookingSampleData.datesFrom(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final selectedSlots = BookingSampleData.timeSlots
        .where((slot) => _selectedSlots.contains(slot.startTime))
        .toList();
    final totalPrice = selectedSlots.fold<int>(
      0,
      (total, slot) => total + slot.price,
    );

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          title: BookingTopBar(
            onBack: () => Navigator.of(context).maybePop(),
            onInformation: _showBookingInformation,
            onNotifications: () => showAdminNotificationsPopup(context),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth > 640
                    ? 24.0
                    : 16.0;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    4,
                    horizontalPadding,
                    20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.openMatchMode) ...[
                        _openMatchBanner(),
                        const SizedBox(height: 18),
                      ],
                      VenueInformationCard(
                        onChangeVenue: _showVenueUnavailable,
                      ),
                      const SizedBox(height: 18),
                      BookingDateSelector(
                        dates: _dates,
                        selectedIndex: _selectedDateIndex,
                        onDateSelected: (index) {
                          setState(() {
                            _selectedDateIndex = index;
                            _selectedSlots.clear();
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      BookingTimeSlotGrid(
                        slots: BookingSampleData.timeSlots,
                        selectedSlots: _selectedSlots,
                        onSlotTap: _toggleSlot,
                      ),
                      const SizedBox(height: 20),
                      SparringOpponentCard(
                        opponent: _selectedOpponent,
                        onChangeOpponent: _showOpponentPicker,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BookingSummaryBar(
            slotCount: selectedSlots.length,
            startTime: selectedSlots.isEmpty
                ? null
                : selectedSlots.first.startTime,
            endTime: selectedSlots.isEmpty ? null : selectedSlots.last.endTime,
            totalPrice: totalPrice,
            isSubmitting: _isSavingBooking,
            buttonLabel: widget.openMatchMode && _publishToFeed
                ? 'Terbitkan Open Match'
                : _publishToFeed
                ? 'Ajak Lawan'
                : 'Simpan Booking',
            onInvite: () => _sendInvitation(selectedSlots),
          ),
          DashboardBottomNavigation(
            selectedLabel: 'BOOKING',
            onItemTap: _handleNavigation,
          ),
        ],
      ),
    );
  }

  Widget _openMatchBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.public, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mode Tantangan Terbuka (Open Match)',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Jadwal akan dipublikasikan ke Feed Sparring dengan patungan 50:50.',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                      'Publikasikan ke Feed Sparring',
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    value: _publishToFeed,
                    onChanged: (value) =>
                        setState(() => _publishToFeed = value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSlot(BookingTimeSlot slot) {
    final slots = BookingSampleData.timeSlots;
    final selected = slots
        .where((item) => _selectedSlots.contains(item.startTime))
        .toList();
    final isSelected = _selectedSlots.contains(slot.startTime);

    if (isSelected && selected.length > 1) {
      final isEndpoint =
          slot.startTime == selected.first.startTime ||
          slot.startTime == selected.last.startTime;
      if (!isEndpoint) {
        _showMessage('Pilih slot di ujung jadwal untuk mengubah durasi.');
        return;
      }
    } else if (!isSelected && selected.isNotEmpty) {
      final extendsSelection =
          selected.last.endTime == slot.startTime ||
          slot.endTime == selected.first.startTime;
      if (!extendsSelection) {
        setState(() {
          _selectedSlots
            ..clear()
            ..add(slot.startTime);
        });
        return;
      }
    }

    setState(() {
      if (isSelected) {
        _selectedSlots.remove(slot.startTime);
      } else {
        _selectedSlots.add(slot.startTime);
      }
    });
  }

  void _handleNavigation(String label) {
    if (label == 'BERANDA') {
      Navigator.of(context).maybePop();
    } else if (label == 'STATUS TANTANGAN') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const SparringChallengeDetailPage(
            challenge: SparringChallengeSampleData.accepted,
          ),
        ),
      );
    } else if (label == 'TIM') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const TeamProfilePage()));
    } else if (label == 'SPARRING') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SparringFeedPage()));
    } else if (label != 'BOOKING') {
      _showMessage('Menu $label belum tersedia.');
    }
  }

  Future<void> _showOpponentPicker() async {
    final opponent = await showModalBottomSheet<SparringOpponent>(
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
                'Pilih lawan sparring',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final opponent in BookingSampleData.opponents)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.surfaceHigh,
                    foregroundColor: AppColors.primary,
                    child: Text(opponent.initials),
                  ),
                  title: Text(opponent.name),
                  subtitle: Text(
                    '★ ${opponent.rating.toStringAsFixed(1)}  •  ${opponent.playStyle}',
                  ),
                  trailing: opponent == _selectedOpponent
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(opponent),
                ),
            ],
          ),
        ),
      ),
    );

    if (opponent != null && mounted) {
      setState(() => _selectedOpponent = opponent);
    }
  }

  void _showBookingInformation() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Informasi booking'),
        content: const Text(
          'Pilih tanggal dan slot yang tersedia. Harga dihitung per jam. '
          'Pembayaran dilakukan setelah ajakan sparring diterima.',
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

  void _showVenueUnavailable() {
    _showMessage('Pilihan lapangan lain belum tersedia.');
  }

  Future<void> _sendInvitation(List<BookingTimeSlot> selectedSlots) async {
    if (_isSavingBooking || selectedSlots.isEmpty) {
      return;
    }

    final session = UserSessionScope.of(context);
    final user = session.currentUser;
    if (user == null) {
      _showMessage('Silakan masuk untuk membuat booking.');
      return;
    }

    final date = _dates[_selectedDateIndex].date;
    final weekday = _dates[_selectedDateIndex].weekday;
    final schedule =
        '$weekday, ${date.day} ${_monthLabels[date.month - 1]} '
        '• ${selectedSlots.first.startTime} – ${selectedSlots.last.endTime}';
    setState(() => _isSavingBooking = true);
    try {
      await session.database.createBooking(
        user: user,
        venue: 'Futsal 35',
        bookingDate: date,
        startTime: selectedSlots.first.startTime,
        endTime: selectedSlots.last.endTime,
        totalPrice: selectedSlots.fold<int>(
          0,
          (total, slot) => total + slot.price,
        ),
        opponentName: _selectedOpponent.name,
      );
    } on DriftWrappedException {
      if (mounted) {
        setState(() => _isSavingBooking = false);
        _showMessage('Booking gagal disimpan. Coba lagi.');
      }
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _isSavingBooking = false);
    if (!_publishToFeed) {
      _showMessage('Booking berhasil disimpan.');
      return;
    }

    final invitation = SparringMatch(
      teamName: user.teamName,
      initials: teamInitials(user.teamName),
      level: 'CASUAL',
      rating: 98.5,
      matchCount: 0,
      venue: 'Futsal 35',
      schedule: schedule,
      paymentLabel: 'MENUNGGU RESPONS',
      distanceKm: 0,
      accentColor: AppColors.primary,
      opponentName: _selectedOpponent.name,
      isOutgoing: true,
      isSplitPayment: true,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SparringFeedPage(initialInvitation: invitation),
      ),
    );
  }

  static const _monthLabels = [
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
