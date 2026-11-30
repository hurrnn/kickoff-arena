import 'package:drift/drift.dart' show DriftWrappedException;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_theme.dart';

class RosterPage extends StatefulWidget {
  const RosterPage({
    super.key,
    required this.teamName,
    required this.database,
    required this.userId,
    this.title,
    this.addButtonLabel = '+ Tambah Pemain',
  });

  final String teamName;
  final AppDatabase database;
  final int userId;
  final String? title;
  final String addButtonLabel;

  @override
  State<RosterPage> createState() => _RosterPageState();
}

class _RosterPageState extends State<RosterPage> {
  final _searchController = TextEditingController();
  String _selectedPosition = 'Semua';
  List<Player> _players = const [];
  late final Stream<List<Player>> _playersStream;

  static const _positions = ['Semua', 'GK', 'Anchor', 'Flank', 'Pivot'];

  @override
  void initState() {
    super.initState();
    _playersStream = widget.database.watchPlayersByUser(widget.userId);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title ?? 'Roster Pemain'),
            Text(widget.teamName, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('roster-members-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama atau nomor punggung',
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final position in _positions)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(position == 'GK' ? 'Kiper / GK' : position),
                        selected: _selectedPosition == position,
                        onSelected: (_) =>
                            setState(() => _selectedPosition = position),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Player>>(
              stream: _playersStream,
              initialData: const [],
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Roster gagal dimuat. Silakan coba lagi.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  );
                }

                final players = snapshot.data ?? const <Player>[];
                _players = players;
                final filteredPlayers = _filteredPlayers(players);
                return Column(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${players.length} anggota terdaftar',
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (filteredPlayers.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'Belum ada pemain yang sesuai.',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                      )
                    else
                      for (final player in filteredPlayers)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _RosterPlayerCard(
                            player: player,
                            onEdit: () => _showPlayerForm(
                              players: players,
                              player: player,
                            ),
                            onDelete: () => _deletePlayer(player),
                            onStarterChanged: (value) =>
                                _updateStarter(player, value),
                          ),
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPlayerForm(players: _players),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(widget.addButtonLabel),
      ),
    );
  }

  List<Player> _filteredPlayers(List<Player> players) {
    final query = _searchController.text.trim().toLowerCase();
    return players.where((player) {
      final matchesQuery =
          query.isEmpty ||
          player.name.toLowerCase().contains(query) ||
          player.jerseyNumber.toString().contains(query.replaceAll('#', ''));
      final matchesPosition =
          _selectedPosition == 'Semua' ||
          player.position.toLowerCase() == _selectedPosition.toLowerCase() ||
          (_selectedPosition == 'GK' &&
              player.position.toLowerCase() == 'kiper');
      return matchesQuery && matchesPosition;
    }).toList();
  }

  Future<void> _showPlayerForm({
    required List<Player> players,
    Player? player,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: player?.name ?? '');
    final numberController = TextEditingController(
      text: player?.jerseyNumber.toString() ?? '',
    );
    var position = player?.position ?? 'Flank';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 20,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    player == null ? 'Tambah Anggota Tim' : 'Edit Pemain',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                      hintText: 'Nama pemain',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama pemain wajib diisi.';
                      }
                      if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                        return 'Nama pemain hanya boleh berisi huruf dan spasi, tanpa simbol';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: numberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nomor punggung',
                      hintText: 'Contoh: 10',
                      prefixText: '#',
                    ),
                    validator: (value) {
                      final number = int.tryParse(value?.trim() ?? '');
                      if (number == null || number < 1 || number > 99) {
                        return 'Masukkan nomor 1 sampai 99.';
                      }
                      final duplicate = players.any(
                        (existing) =>
                            existing.id != player?.id &&
                            existing.jerseyNumber == number,
                      );
                      return duplicate
                          ? 'Nomor punggung sudah digunakan.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: position,
                    decoration: const InputDecoration(
                      labelText: 'Posisi bermain',
                    ),
                    items: const [
                      DropdownMenuItem(value: 'GK', child: Text('Kiper / GK')),
                      DropdownMenuItem(value: 'Anchor', child: Text('Anchor')),
                      DropdownMenuItem(value: 'Flank', child: Text('Flank')),
                      DropdownMenuItem(value: 'Pivot', child: Text('Pivot')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => position = value);
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }
                      try {
                        if (player == null) {
                          await widget.database.addPlayer(
                            userId: widget.userId,
                            name: nameController.text,
                            jerseyNumber: int.parse(numberController.text),
                            position: position,
                          );
                        } else {
                          final updated = await widget.database.updatePlayer(
                            playerId: player.id,
                            name: nameController.text,
                            jerseyNumber: int.parse(numberController.text),
                            position: position,
                            isStarter: player.isStarter,
                          );
                          if (!updated) {
                            throw StateError('Pemain tidak ditemukan.');
                          }
                        }
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      } on DriftWrappedException {
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Pemain gagal disimpan. Coba lagi.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: Icon(
                      player == null ? Icons.add : Icons.save_outlined,
                    ),
                    label: Text(player == null ? 'Simpan Pemain' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameController.dispose();
      numberController.dispose();
    });
  }

  Future<void> _updateStarter(Player player, bool isStarter) async {
    if (isStarter && _players.where((member) => member.isStarter).length >= 5) {
      _showMessage('Lineup futsal maksimal terdiri dari 5 starter.');
      return;
    }

    try {
      final updated = await widget.database.updatePlayer(
        playerId: player.id,
        name: player.name,
        jerseyNumber: player.jerseyNumber,
        position: player.position,
        isStarter: isStarter,
      );
      if (!updated) {
        throw StateError('Pemain tidak ditemukan.');
      }
    } on DriftWrappedException {
      _showMessage('Status starter gagal diperbarui.');
    }
  }

  Future<void> _deletePlayer(Player player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pemain?'),
        content: Text('Hapus pemain ${player.name} dari roster?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }

    try {
      final deletedRows = await widget.database.deletePlayer(player.id);
      if (deletedRows != 1) {
        _showMessage('Pemain gagal dihapus.');
        return;
      }
      _showMessage('${player.name} berhasil dihapus dari roster.');
    } on DriftWrappedException {
      _showMessage('Pemain gagal dihapus.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RosterPlayerCard extends StatelessWidget {
  const _RosterPlayerCard({
    required this.player,
    required this.onEdit,
    required this.onDelete,
    required this.onStarterChanged,
  });

  final Player player;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onStarterChanged;

  @override
  Widget build(BuildContext context) {
    final positionColor = switch (player.position.toLowerCase()) {
      'gk' || 'kiper' => AppColors.primary,
      'anchor' => const Color(0xFF60A5FA),
      'flank' => AppColors.secondary,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceHighest),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              '#${player.jerseyNumber.toString().padLeft(2, '0')}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _InfoBadge(
                      label: player.position == 'GK'
                          ? 'Kiper / GK'
                          : player.position,
                      color: positionColor,
                    ),
                    _InfoBadge(
                      label: player.isStarter ? 'Starter' : 'Cadangan',
                      color: player.isStarter
                          ? AppColors.primary
                          : AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi pemain',
            onSelected: (action) {
              if (action == 'edit') {
                onEdit();
              } else if (action == 'delete') {
                onDelete();
              } else {
                onStarterChanged(!player.isStarter);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'starter',
                child: Text(
                  player.isStarter ? 'Jadikan cadangan' : 'Jadikan starter',
                ),
              ),
              const PopupMenuItem(value: 'edit', child: Text('Edit pemain')),
            ],
          ),
          IconButton(
            tooltip: 'Hapus pemain',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            color: Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
