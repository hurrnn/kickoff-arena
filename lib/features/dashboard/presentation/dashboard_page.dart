import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/admin_notifications_popup.dart';
import '../../../core/widgets/section_heading.dart';
import '../../../core/session/user_session.dart';
import '../../../core/database/database.dart';
import '../../booking/presentation/booking_page.dart';
import '../../sparring/models/sparring_challenge_sample_data.dart';
import '../../sparring/presentation/sparring_challenge_detail_page.dart';
import '../../sparring/presentation/sparring_feed_page.dart';
import '../../team/presentation/team_profile_page.dart';
import 'roster_page.dart';
import 'widgets/dashboard_bottom_navigation.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/lineup_section.dart';
import 'widgets/quick_actions_section.dart';
import 'widgets/upcoming_match_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.user});

  final User? user;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _lineupKey = GlobalKey();
  Stream<List<Player>>? _playersStream;
  AppDatabase? _streamDatabase;
  int? _streamUserId;

  @override
  Widget build(BuildContext context) {
    final session = UserSessionScope.maybeOf(context);
    final user = widget.user ?? session?.currentUser;
    final database = session?.database;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.background,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          title: DashboardHeader(
            teamName: user?.teamName ?? 'Garuda Muda FC',
            captainName: user?.captainName ?? 'Reza Pratama',
            onNotificationsTap: () => showAdminNotificationsPopup(context),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: database == null || user == null
                ? const Center(
                    child: Text('Data roster tidak tersedia untuk sesi ini.'),
                  )
                : StreamBuilder<List<Player>>(
                    stream: _watchPlayers(database, user.id),
                    initialData: const [],
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Roster gagal dimuat. Silakan coba lagi.',
                          ),
                        );
                      }
                      final players = snapshot.data ?? const <Player>[];
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final horizontalPadding = constraints.maxWidth > 640
                              ? 24.0
                              : 16.0;
                          return SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              14,
                              horizontalPadding,
                              28,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _upcomingMatchSection(),
                                const SizedBox(height: 24),
                                QuickActionsSection(
                                  rosterCount: players.length,
                                  onActionTap: _handleQuickAction,
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  key: _lineupKey,
                                  child: LineupSection(
                                    database: database,
                                    players: players,
                                    teamName: user.teamName,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ),
      ),
      bottomNavigationBar: DashboardBottomNavigation(
        onItemTap: (label) {
          if (label == 'BOOKING') {
            _openBooking();
          } else if (label == 'SPARRING') {
            _openSparringFeed();
          } else if (label == 'STATUS TANTANGAN') {
            _openChallengeStatus();
          } else if (label == 'TIM') {
            _openTeamProfile();
          } else if (label != 'BERANDA') {
            _showUnavailableMessage('Menu $label belum tersedia.');
          }
        },
      ),
    );
  }

  Stream<List<Player>> _watchPlayers(AppDatabase database, int userId) {
    if (_streamDatabase != database || _streamUserId != userId) {
      _streamDatabase = database;
      _streamUserId = userId;
      _playersStream = database.watchPlayersByUser(userId);
    }
    return _playersStream!;
  }

  void _openBooking({bool openMatchMode = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookingPage(openMatchMode: openMatchMode),
      ),
    );
  }

  void _openSparringFeed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SparringFeedPage()));
  }

  void _openChallengeStatus() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SparringChallengeDetailPage(
          challenge: SparringChallengeSampleData.accepted,
        ),
      ),
    );
  }

  void _openTeamProfile() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TeamProfilePage()));
  }

  void _handleQuickAction(String action) {
    if (action == 'Sewa Lapangan') {
      _openBooking();
    } else if (action == 'Cari Sparring') {
      _openSparringFeed();
    } else if (action == 'Buat Tantangan') {
      _openBooking(openMatchMode: true);
    } else if (action == 'Roster Pemain') {
      final session = UserSessionScope.maybeOf(context);
      final user = widget.user ?? session?.currentUser;
      final database = session?.database;
      if (user == null || database == null) {
        _showUnavailableMessage('Sesi pengguna tidak tersedia.');
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RosterPage(
            teamName: user.teamName,
            database: database,
            userId: user.id,
          ),
        ),
      );
    } else {
      _showUnavailableMessage('$action belum tersedia.');
    }
  }

  Widget _upcomingMatchSection() {
    return Column(
      children: [
        AppSectionHeading(
          title: 'Pertandingan Terdekat',
          showIndicator: true,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: const Text(
              'Besok, 19:00 WIB',
              style: TextStyle(color: AppColors.primary, fontSize: 10),
            ),
          ),
        ),
        const SizedBox(height: 12),
        UpcomingMatchCard(
          teamName:
              UserSessionScope.maybeOf(context)?.currentUser?.teamName ??
              'Garuda Muda FC',
          onOpenLineup: _scrollToLineup,
          onShareTap: () =>
              _showUnavailableMessage('Berbagi pertandingan belum tersedia.'),
        ),
      ],
    );
  }

  Future<void> _scrollToLineup() async {
    final lineupContext = _lineupKey.currentContext;
    if (lineupContext == null) {
      return;
    }

    await Scrollable.ensureVisible(
      lineupContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: 0.05,
    );
  }

  void _showUnavailableMessage([
    String message = 'Notifikasi belum tersedia.',
  ]) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
