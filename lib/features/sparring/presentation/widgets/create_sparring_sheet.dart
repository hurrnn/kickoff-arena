import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_match.dart';

class CreateSparringSheet extends StatefulWidget {
  const CreateSparringSheet({super.key, required this.teamName});

  final String teamName;

  @override
  State<CreateSparringSheet> createState() => _CreateSparringSheetState();
}

class _CreateSparringSheetState extends State<CreateSparringSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _teamController = TextEditingController(text: widget.teamName);
  final _venueController = TextEditingController(text: 'GOR Futsal 35');
  final _scheduleController = TextEditingController(
    text: 'Besok  •  20:00 – 22:00',
  );
  bool _splitPayment = true;

  @override
  void dispose() {
    _teamController.dispose();
    _venueController.dispose();
    _scheduleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Buat Tantangan Sparring',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Tantangan ini akan ditampilkan di feed sebagai data lokal.',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 18),
                _field(
                  controller: _teamController,
                  label: 'Nama tim',
                  hint: 'Contoh: Garuda Muda FC',
                  readOnly: true,
                ),
                const SizedBox(height: 12),
                _field(
                  controller: _venueController,
                  label: 'Venue',
                  hint: 'Nama lapangan',
                ),
                const SizedBox(height: 12),
                _field(
                  controller: _scheduleController,
                  label: 'Jadwal',
                  hint: 'Hari dan jam pertandingan',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Skema pembayaran',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Split 50:50'),
                      selected: _splitPayment,
                      onSelected: (_) => setState(() => _splitPayment = true),
                    ),
                    ChoiceChip(
                      label: const Text('Kalah bayar full'),
                      selected: !_splitPayment,
                      onSelected: (_) => setState(() => _splitPayment = false),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Terbitkan Tantangan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      textCapitalization: TextCapitalization.words,
      validator: (value) =>
          value == null || value.trim().isEmpty ? '$label wajib diisi.' : null,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final teamName = _teamController.text.trim();
    final initials = teamName
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();
    Navigator.of(context).pop(
      SparringMatch(
        teamName: teamName,
        initials: initials,
        level: 'CASUAL',
        rating: 0,
        matchCount: 0,
        venue: _venueController.text.trim(),
        schedule: _scheduleController.text.trim(),
        paymentLabel: _splitPayment ? 'SPLIT  •  50:50' : 'KALAH BAYAR FULL',
        distanceKm: 0,
        accentColor: AppColors.primaryContainer,
        isSplitPayment: _splitPayment,
      ),
    );
  }
}
