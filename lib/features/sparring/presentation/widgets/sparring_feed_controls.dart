import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_match.dart';

class SparringFeedControls extends StatelessWidget {
  const SparringFeedControls({
    super.key,
    required this.searchController,
    required this.selectedFilter,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterChanged,
    required this.matchCount,
  });

  final TextEditingController searchController;
  final SparringFilter selectedFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<SparringFilter> onFilterChanged;
  final int matchCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 42,
                child: TextField(
                  controller: searchController,
                  onChanged: onSearchChanged,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 20),
                    hintText: 'Cari lawan, tanggal, venue...',
                    suffixIcon: searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Bersihkan pencarian',
                            onPressed: onClearSearch,
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                          ),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(9),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 42,
              width: 42,
              child: IconButton.filled(
                onPressed: () => _showFilters(context),
                tooltip: 'Filter',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.onSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                icon: const Icon(Icons.tune, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'Semua ($matchCount)',
                isSelected: selectedFilter == SparringFilter.all,
                onTap: () => onFilterChanged(SparringFilter.all),
              ),
              _FilterChip(
                label: 'Terdekat (< 5 km)',
                isSelected: selectedFilter == SparringFilter.nearby,
                onTap: () => onFilterChanged(SparringFilter.nearby),
              ),
              _FilterChip(
                label: 'Split 50:50',
                isSelected: selectedFilter == SparringFilter.split,
                onTap: () => onFilterChanged(SparringFilter.split),
              ),
              _FilterChip(
                label: 'Kalah Bayar',
                isSelected: selectedFilter == SparringFilter.losingPays,
                onTap: () => onFilterChanged(SparringFilter.losingPays),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showFilters(BuildContext context) async {
    final filter = await showModalBottomSheet<SparringFilter>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter pertandingan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final option in _filterOptions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.label),
                  trailing: selectedFilter == option.filter
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(option.filter),
                ),
            ],
          ),
        ),
      ),
    );

    if (filter != null) {
      onFilterChanged(filter);
    }
  }

  static const _filterOptions = [
    (filter: SparringFilter.all, label: 'Semua pertandingan'),
    (filter: SparringFilter.nearby, label: 'Terdekat, di bawah 5 km'),
    (filter: SparringFilter.split, label: 'Biaya split 50:50'),
    (filter: SparringFilter.losingPays, label: 'Tim yang kalah membayar'),
  ];
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
