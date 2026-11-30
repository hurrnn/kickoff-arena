import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/session/user_session.dart';
import '../../../core/utils/team_identity.dart';
import '../../../core/widgets/admin_notifications_popup.dart';
import '../../booking/presentation/booking_page.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../dashboard/presentation/widgets/dashboard_bottom_navigation.dart';
import '../models/sparring_challenge.dart';
import '../models/sparring_challenge_sample_data.dart';
import '../models/sparring_match.dart';
import '../models/sparring_sample_data.dart';
import '../../team/presentation/team_profile_page.dart';
import 'sparring_challenge_detail_page.dart';
import 'widgets/create_sparring_sheet.dart';
import 'widgets/sparring_feed_controls.dart';
import 'widgets/sparring_feed_header.dart';
import 'widgets/sparring_match_card.dart';

class SparringFeedPage extends StatefulWidget {
  const SparringFeedPage({super.key, this.initialInvitation});

  final SparringMatch? initialInvitation;

  @override
  State<SparringFeedPage> createState() => _SparringFeedPageState();
}

class _SparringFeedPageState extends State<SparringFeedPage> {
  final _searchController = TextEditingController();
  late final List<SparringMatch> _matches = [
    ?widget.initialInvitation,
    ...SparringSampleData.matches,
  ];
  SparringFilter _selectedFilter = SparringFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleMatches = _filteredMatches;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: SparringFeedHeader(
          teamInitials: teamInitials(
            UserSessionScope.of(context).currentUser?.teamName ?? '',
          ),
          onNotificationsTap: _showNotifications,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.icon(
                      onPressed: _createOpenMatch,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Buat Open Match'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SparringFeedControls(
                    searchController: _searchController,
                    selectedFilter: _selectedFilter,
                    onSearchChanged: (_) => setState(() {}),
                    onClearSearch: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    onFilterChanged: (filter) {
                      setState(() => _selectedFilter = filter);
                    },
                    matchCount: _matches.length,
                  ),
                  const SizedBox(height: 14),
                  _sectionHeader(visibleMatches.length),
                  const SizedBox(height: 10),
                  if (visibleMatches.isEmpty)
                    _emptyState()
                  else
                    for (final match in visibleMatches) ...[
                      SparringMatchCard(
                        match: match,
                        onChallenge: match.isOutgoing
                            ? null
                            : () => _confirmChallenge(match),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: DashboardBottomNavigation(
        selectedLabel: 'SPARRING',
        onItemTap: _handleNavigation,
      ),
    );
  }

  List<SparringMatch> get _filteredMatches {
    final query = _searchController.text.trim().toLowerCase();
    return _matches.where((match) {
      final matchesQuery =
          query.isEmpty ||
          match.teamName.toLowerCase().contains(query) ||
          (match.opponentName?.toLowerCase().contains(query) ?? false) ||
          match.venue.toLowerCase().contains(query) ||
          match.schedule.toLowerCase().contains(query);
      if (!matchesQuery) {
        return false;
      }

      return switch (_selectedFilter) {
        SparringFilter.all => true,
        SparringFilter.nearby => match.distanceKm < 5,
        SparringFilter.split => match.isSplitPayment,
        SparringFilter.losingPays => !match.isSplitPayment,
      };
    }).toList();
  }

  Widget _sectionHeader(int matchCount) {
    return Row(
      children: [
        const Icon(Icons.circle, color: AppColors.secondary, size: 11),
        const SizedBox(width: 8),
        Text(
          '$matchCount Ajakan Booking',
          style: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 7),
        const Expanded(
          child: Text(
            '• Futsal 35',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          const Icon(Icons.search_off, color: AppColors.outline, size: 38),
          const SizedBox(height: 10),
          const Text(
            'Tidak ada ajakan yang cocok.',
            style: TextStyle(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () {
              _searchController.clear();
              setState(() => _selectedFilter = SparringFilter.all);
            },
            child: const Text('Hapus pencarian dan filter'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmChallenge(SparringMatch match) async {
    if (!mounted) {
      return;
    }

    final user = UserSessionScope.of(context).currentUser;
    if (user == null) {
      _showMessage('Silakan masuk untuk menerima tantangan.');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SparringChallengeDetailPage(
          challenge: SparringChallengeDetails(
            challengeId: 'SPAR-${match.initials}',
            challengerName: match.teamName,
            opponentName: user.teamName,
            opponentCaptain: 'Kapten ${user.captainName}',
            venue: match.venue,
            floorType: 'Vinyl Pro',
            schedule: match.schedule,
            durationHours: 2,
            totalCost: 200000,
            challengerShare: 100000,
            opponentShare: 100000,
            status: SparringChallengeStatus.accepted,
          ),
        ),
      ),
    );
  }

  Future<void> _createOpenMatch() async {
    final user = UserSessionScope.of(context).currentUser;
    if (user == null) {
      _showMessage('Silakan masuk untuk membuat tantangan.');
      return;
    }

    final match = await showModalBottomSheet<SparringMatch>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (_) => CreateSparringSheet(teamName: user.teamName),
    );
    if (match != null && mounted) {
      setState(() => _matches.insert(0, match));
    }
  }

  void _handleNavigation(String label) {
    if (label == 'SPARRING') {
      return;
    }
    if (label == 'BERANDA') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              DashboardPage(user: UserSessionScope.of(context).currentUser),
        ),
      );
    } else if (label == 'BOOKING') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const BookingPage()));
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
    } else {
      _showMessage('Menu $label belum tersedia.');
    }
  }

  void _showNotifications() {
    showAdminNotificationsPopup(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
