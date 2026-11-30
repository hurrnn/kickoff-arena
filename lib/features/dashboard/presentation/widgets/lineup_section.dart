import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show DriftWrappedException;

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/widgets/section_heading.dart';
import '../../../../../core/database/database.dart';
import '../../models/dashboard_models.dart';

class LineupSection extends StatefulWidget {
  const LineupSection({
    super.key,
    required this.database,
    required this.players,
    required this.teamName,
  });

  final AppDatabase database;
  final List<Player> players;
  final String teamName;

  @override
  State<LineupSection> createState() => _LineupSectionState();
}

class _LineupSectionState extends State<LineupSection> {
  String _formation = '1–2–1';

  List<DashboardPlayer> get _startingPlayers => [
    for (final player in widget.players.where((player) => player.isStarter))
      DashboardPlayer(
        number: player.jerseyNumber.toString().padLeft(2, '0'),
        name: player.name,
        position: player.position,
      ),
  ];

  List<DashboardBenchPlayer> get _benchPlayers => [
    for (final player in widget.players.where((player) => !player.isStarter))
      DashboardBenchPlayer(
        number: player.jerseyNumber.toString().padLeft(2, '0'),
        name: player.name,
        position: player.position,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final startingPlayers = _startingPlayers;
    final benchPlayers = _benchPlayers;
    return Column(
      children: [
        AppSectionHeading(
          title: 'Lineup Pertandingan Besok',
          trailing: OutlinedButton.icon(
            onPressed: _openLineupEditor,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 38),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            icon: const Icon(Icons.tune, size: 15),
            label: const Text(
              'Atur Lineup',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '${widget.teamName} • ${startingPlayers.length} Starter • ${benchPlayers.length} Cadangan Siap',
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _PitchLineupCard(formation: _formation, players: startingPlayers),
        const SizedBox(height: 16),
        _BenchSection(players: benchPlayers),
      ],
    );
  }

  Future<void> _openLineupEditor() async {
    var selectedFormation = _formation;
    final selectedPlayerIds = widget.players
        .where((player) => player.isStarter)
        .map((player) => player.id)
        .toSet();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Atur Lineup',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'FORMASI',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['1–2–1', '2–1–1', '1–1–2', '3–1'].map((
                      formation,
                    ) {
                      final selected = selectedFormation == formation;
                      return ChoiceChip(
                        label: Text(formation),
                        selected: selected,
                        onSelected: (_) {
                          setSheetState(() => selectedFormation = formation);
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: selected
                              ? AppColors.onPrimary
                              : AppColors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'PEMAIN STARTER (MAKS. 5)',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.players.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'Tambahkan pemain ke roster terlebih dahulu.',
                      ),
                    )
                  else
                    for (final player in widget.players)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selectedPlayerIds.contains(player.id),
                        title: Text(player.name),
                        subtitle: Text(
                          '#${player.jerseyNumber.toString().padLeft(2, '0')} • ${player.position}',
                        ),
                        onChanged: (selected) {
                          if (selected == true &&
                              selectedPlayerIds.length >= 5) {
                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Lineup futsal maksimal terdiri dari 5 starter.',
                                ),
                              ),
                            );
                            return;
                          }
                          setSheetState(() {
                            if (selected == true) {
                              selectedPlayerIds.add(player.id);
                            } else {
                              selectedPlayerIds.remove(player.id);
                            }
                          });
                        },
                      ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (selectedPlayerIds.length > 5) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Lineup futsal maksimal terdiri dari 5 starter.',
                              ),
                            ),
                          );
                          return;
                        }
                        Navigator.of(sheetContext).pop(true);
                      },
                      child: const Text('Simpan Lineup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (saved != true || !mounted) {
      return;
    }

    try {
      await widget.database.transaction(() async {
        for (final player in widget.players) {
          final updated = await widget.database.updatePlayer(
            playerId: player.id,
            name: player.name,
            jerseyNumber: player.jerseyNumber,
            position: player.position,
            isStarter: selectedPlayerIds.contains(player.id),
          );
          if (!updated) {
            throw StateError('Pemain roster berubah saat menyimpan lineup.');
          }
        }
      });
      if (mounted) {
        setState(() => _formation = selectedFormation);
      }
    } on DriftWrappedException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lineup gagal disimpan. Coba lagi.')),
        );
      }
    }
  }
}

class _PitchLineupCard extends StatelessWidget {
  const _PitchLineupCard({required this.formation, required this.players});

  final String formation;
  final List<DashboardPlayer> players;

  @override
  Widget build(BuildContext context) {
    final playerPositions = switch (formation) {
      '2–1–1' => const [
        Alignment(0, -0.82),
        Alignment(-0.75, -0.28),
        Alignment(0.75, -0.28),
        Alignment(0, 0.45),
        Alignment(0, 0.88),
      ],
      '1–1–2' => const [
        Alignment(0, -0.82),
        Alignment(0, -0.28),
        Alignment(0, 0.18),
        Alignment(-0.72, 0.62),
        Alignment(0.72, 0.62),
      ],
      '3–1' => const [
        Alignment(0, -0.82),
        Alignment(-0.82, -0.28),
        Alignment(0, -0.28),
        Alignment(0.82, -0.28),
        Alignment(0, 0.82),
      ],
      _ => const [
        Alignment(0, -0.82),
        Alignment(-0.88, -0.12),
        Alignment(0.88, -0.12),
        Alignment(0, 0.52),
        Alignment(0, 0.88),
      ],
    };
    final visiblePlayers = players.take(playerPositions.length).toList();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                formation,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 320,
            width: double.infinity,
            child: Stack(
              children: [
                const Positioned.fill(child: _PitchMarkings()),
                for (var index = 0; index < visiblePlayers.length; index++)
                  Align(
                    alignment: playerPositions[index],
                    child: _StartingPlayerChip(player: visiblePlayers[index]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PitchMarkings extends StatelessWidget {
  const _PitchMarkings();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PitchPainter());
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.outline.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final bounds = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(15),
    );
    canvas.drawRRect(bounds, line);
    canvas.drawLine(
      Offset(4, size.height / 2),
      Offset(size.width - 4, size.height / 2),
      line,
    );
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 34, line);

    final goalWidth = size.width * 0.34;
    final goalLeft = (size.width - goalWidth) / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(goalLeft, 4, goalWidth, 34),
        const Radius.circular(6),
      ),
      line,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(goalLeft, size.height - 38, goalWidth, 34),
        const Radius.circular(6),
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StartingPlayerChip extends StatelessWidget {
  const _StartingPlayerChip({required this.player});

  final DashboardPlayer player;

  @override
  Widget build(BuildContext context) {
    final accent = player.isCaptain ? AppColors.secondary : AppColors.primary;
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            child: Text(
              player.number,
              style: const TextStyle(
                color: AppColors.background,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        player.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (player.isCaptain) ...[
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.shield,
                        color: AppColors.secondary,
                        size: 10,
                      ),
                    ],
                  ],
                ),
                Text(
                  player.position.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontSize: 7,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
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

class _BenchSection extends StatelessWidget {
  const _BenchSection({required this.players});

  final List<DashboardBenchPlayer> players;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: 'Substitusi / Cadangan (${players.length})',
          trailing: Text(
            'Siap Bertanding',
            style: TextStyle(color: AppColors.primary, fontSize: 10),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 58,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: players.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                _BenchPlayerChip(player: players[index]),
          ),
        ),
      ],
    );
  }
}

class _BenchPlayerChip extends StatelessWidget {
  const _BenchPlayerChip({required this.player});

  final DashboardBenchPlayer player;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 142),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '#${player.number}',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.name,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                player.position,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
