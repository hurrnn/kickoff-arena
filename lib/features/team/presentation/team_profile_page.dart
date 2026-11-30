import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show DriftWrappedException;

import '../../../core/theme/app_theme.dart';
import '../../../core/session/user_session.dart';
import '../../../core/utils/team_identity.dart';
import '../../../core/widgets/admin_notifications_popup.dart';
import '../../booking/presentation/booking_page.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../dashboard/presentation/roster_page.dart';
import '../../dashboard/presentation/widgets/dashboard_bottom_navigation.dart';
import '../../sparring/models/sparring_challenge_sample_data.dart';
import '../../sparring/presentation/sparring_challenge_detail_page.dart';
import '../../sparring/presentation/sparring_feed_page.dart';

class TeamProfilePage extends StatefulWidget {
  const TeamProfilePage({super.key});

  @override
  State<TeamProfilePage> createState() => _TeamProfilePageState();
}

class _TeamProfilePageState extends State<TeamProfilePage> {
  int _selectedTab = 0;
  String _teamName = 'Garuda Muda FC';
  String _captainName = 'Reza Pratama';
  String _location = 'Jaksel';
  bool _matchNotifications = true;
  bool _challengeNotifications = true;
  bool _publicProfile = true;
  bool _identityInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_identityInitialized) {
      return;
    }

    final user = UserSessionScope.of(context).currentUser;
    if (user == null) {
      return;
    }
    _teamName = user.teamName;
    _captainName = user.captainName;
    _identityInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppColors.primary, size: 22),
            SizedBox(width: 10),
            Text(
              'PROFIL & STATISTIK TIM',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: _showSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: _showNotifications,
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _teamHeader(),
                const SizedBox(height: 14),
                _tabBar(),
                const SizedBox(height: 16),
                if (_selectedTab == 0) ...[
                  _performanceSection(),
                  const SizedBox(height: 14),
                  _tournamentCard(),
                  const SizedBox(height: 18),
                  _recentMatches(),
                ] else if (_selectedTab == 1)
                  _statsTab()
                else
                  _historyTab(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: DashboardBottomNavigation(
        selectedLabel: 'TIM',
        onItemTap: _handleNavigation,
      ),
    );
  }

  Widget _teamHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                child: Text(
                  teamInitials(_teamName),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _teamName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Kapten $_captainName • $_location',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        _miniInfo(Icons.star_rounded, '995 Fitur Preu'),
                        _miniInfo(Icons.location_on_outlined, 'Divisi 1'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showRoster,
                  icon: const Icon(Icons.group_outlined, size: 18),
                  label: const Text('Kelola Roster'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _showEditProfile,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit Profil'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.secondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _tabBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _tabButton(0, Icons.grid_view_rounded, 'Overview'),
          _tabButton(1, Icons.bar_chart_rounded, 'Stats'),
          _tabButton(2, Icons.history, 'History'),
        ],
      ),
    );
  }

  Widget _tabButton(int index, IconData icon, String label) {
    final selected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? AppColors.onPrimary
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _performanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'PERFORMA TIM',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            Flexible(
              child: Text(
                _teamName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ),
            Text(
              '↗ 66,7% Win Rate',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.95,
          children: const [
            _StatTile(
              label: 'WIN RATE',
              value: '66,7%',
              caption: 'Tinggi (Top 5%)',
            ),
            _StatTile(label: 'MAIN', value: '12', caption: 'Laga'),
            _StatTile(label: 'MENANG', value: '8', caption: 'W'),
            _StatTile(label: 'SERI', value: '2', caption: 'T'),
            _StatTile(label: 'GOL MASUK', value: '42', caption: '3.5 / laga'),
            _StatTile(label: 'KEBOBOLAN', value: '24', caption: '2.0 / laga'),
            _StatTile(label: 'CLEAN SHEETS', value: '3', caption: '25% Ratio'),
            _StatTile(label: 'POSISI', value: '#2', caption: 'Jaksel'),
          ],
        ),
      ],
    );
  }

  Widget _tournamentCard() {
    return InkWell(
      onTap: _showTournament,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.outline.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                color: AppColors.primary,
                size: 30,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'View Tournament',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Bracket',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Liga Kompetisi Jabodetabek 2024',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 64,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                children: [
                  Text(
                    'BESAR',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Buka',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  Widget _recentMatches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LAGA TERAKHIR',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        const Text(
          '3 Pertandingan Terbaru',
          style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
        ),
        const SizedBox(height: 10),
        _matchResult(
          'WIN',
          'vs Thunder FC',
          '5 - 3',
          '01 Nov • Apex Arena Court 1',
        ),
        const SizedBox(height: 8),
        _matchResult(
          'DRAW',
          'vs Sparta FC',
          '2 - 2',
          '25 Okt • Apex Arena Court 2',
        ),
        const SizedBox(height: 8),
        _matchResult(
          'WIN',
          'vs Elang Muda FC',
          '4 - 1',
          '20 Okt • Apex Arena Court 3',
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _selectedTab = 2),
            child: const Text('Lihat Semua Riwayat Pertandingan  →'),
          ),
        ),
      ],
    );
  }

  Widget _matchResult(
    String result,
    String opponent,
    String score,
    String detail,
  ) {
    final resultColor = result == 'WIN'
        ? AppColors.primary
        : AppColors.secondary;
    return InkWell(
      onTap: () => _showMatchDetail(result, opponent, score, detail),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                color: resultColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                result,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: result == 'WIN'
                      ? AppColors.onPrimary
                      : AppColors.onSecondary,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$opponent - $score',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'STATISTIK LENGKAP',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            _StatTile(label: 'SHOTS', value: '156', caption: '13.0 / laga'),
            _StatTile(
              label: 'ACCURACY',
              value: '71%',
              caption: 'Tembakan tepat',
            ),
            _StatTile(label: 'PASS', value: '1.248', caption: '104 / laga'),
            _StatTile(label: 'FOULS', value: '38', caption: '3.2 / laga'),
          ],
        ),
      ],
    );
  }

  Widget _historyTab() {
    return Column(
      children: [
        _matchResult(
          'WIN',
          'vs Thunder FC',
          '5 - 3',
          '01 Nov • Apex Arena Court 1',
        ),
        const SizedBox(height: 8),
        _matchResult(
          'DRAW',
          'vs Sparta FC',
          '2 - 2',
          '25 Okt • Apex Arena Court 2',
        ),
        const SizedBox(height: 8),
        _matchResult(
          'WIN',
          'vs Elang Muda FC',
          '4 - 1',
          '20 Okt • Apex Arena Court 3',
        ),
      ],
    );
  }

  Future<void> _showEditProfile() async {
    final teamController = TextEditingController(text: _teamName);
    final captainController = TextEditingController(text: _captainName);
    final locationController = TextEditingController(text: _location);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil Tim'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: teamController,
                decoration: const InputDecoration(labelText: 'Nama Tim'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: captainController,
                decoration: const InputDecoration(labelText: 'Nama Kapten'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(labelText: 'Lokasi'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      final nextTeamName = teamController.text.trim().isEmpty
          ? _teamName
          : teamController.text.trim();
      final nextCaptainName = captainController.text.trim().isEmpty
          ? _captainName
          : captainController.text.trim();
      try {
        await UserSessionScope.of(
          context,
        ).updateProfile(captainName: nextCaptainName, teamName: nextTeamName);
        if (!mounted) {
          return;
        }
        setState(() {
          _teamName = nextTeamName;
          _captainName = nextCaptainName;
          _location = locationController.text.trim().isEmpty
              ? _location
              : locationController.text.trim();
        });
        _showMessage('Profil tim berhasil diperbarui.');
      } on DriftWrappedException {
        if (mounted) {
          _showMessage('Profil gagal disimpan. Coba lagi.');
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      teamController.dispose();
      captainController.dispose();
      locationController.dispose();
    });
  }

  Future<void> _showRoster() async {
    final session = UserSessionScope.of(context);
    final user = session.currentUser;
    if (user == null) {
      _showMessage('Sesi pengguna tidak tersedia.');
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RosterPage(
          teamName: _teamName,
          title: 'Roster $_teamName',
          addButtonLabel: 'Tambah Pemain',
          database: session.database,
          userId: user.id,
        ),
      ),
    );
  }

  Future<void> _showNotifications() async {
    await showAdminNotificationsPopup(context);
  }

  Future<void> _showSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Pengaturan Tim',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifikasi pertandingan'),
                  value: _matchNotifications,
                  onChanged: (value) {
                    setState(() => _matchNotifications = value);
                    setSheetState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifikasi tantangan'),
                  value: _challengeNotifications,
                  onChanged: (value) {
                    setState(() => _challengeNotifications = value);
                    setSheetState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Profil tim publik'),
                  value: _publicProfile,
                  onChanged: (value) {
                    setState(() => _publicProfile = value);
                    setSheetState(() {});
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout, color: Colors.redAccent),
                  title: const Text('Keluar dari akun'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _signOut();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await UserSessionScope.of(context).signOut();
    } on SessionPersistenceException {
      if (mounted) {
        _showMessage('Sesi gagal dihapus. Coba keluar kembali.');
      }
      return;
    }

    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _showTournament() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('View Tournament Bracket'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Liga Kompetisi Jabodetabek 2024'),
            SizedBox(height: 12),
            Text('Babak: Semifinal'),
            Text('Posisi tim: 2 besar Jakarta Selatan'),
            Text('Lawan berikutnya: Thunder FC'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _showMatchDetail(
    String result,
    String opponent,
    String score,
    String detail,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$opponent - $score'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(detail),
            const SizedBox(height: 10),
            Text('Hasil: $result'),
            const Text('Lapangan: Apex Futsal Arena'),
            const Text('Durasi: 90 menit'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _handleNavigation(String label) {
    if (label == 'TIM') {
      return;
    }
    if (label == 'BERANDA') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const DashboardPage()),
      );
    } else if (label == 'BOOKING') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const BookingPage()));
    } else if (label == 'SPARRING') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SparringFeedPage()));
    } else if (label == 'STATUS TANTANGAN') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const SparringChallengeDetailPage(
            challenge: SparringChallengeSampleData.accepted,
          ),
        ),
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.caption,
  });

  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }
}
