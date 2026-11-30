import 'package:flutter/material.dart';

import '../../../../../core/widgets/section_heading.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../models/booking_models.dart';

class BookingDateSelector extends StatelessWidget {
  const BookingDateSelector({
    super.key,
    required this.dates,
    required this.selectedIndex,
    required this.onDateSelected,
  });

  final List<BookingDate> dates;
  final int selectedIndex;
  final ValueChanged<int> onDateSelected;

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final selectedDate = dates[selectedIndex].date;
    return Column(
      children: [
        AppSectionHeading(
          title: 'Pilih Jadwal Main',
          trailing: Text(
            '${_monthNames[selectedDate.month - 1]} ${selectedDate.year}',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 0; index < dates.length; index++) ...[
              if (index > 0) const SizedBox(width: 7),
              Expanded(
                child: _BookingDateCard(
                  date: dates[index],
                  selected: index == selectedIndex,
                  onTap: () => onDateSelected(index),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 7,
          children: [
            _DateLegend(color: AppColors.surfaceHighest, label: 'Tersedia'),
            _DateLegend(color: AppColors.primary, label: 'Dipilih'),
            _DateLegend(color: Color(0xFF9A394B), label: 'Terpesan'),
          ],
        ),
      ],
    );
  }
}

class _BookingDateCard extends StatelessWidget {
  const _BookingDateCard({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final BookingDate date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.background : AppColors.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${date.weekday}, ${date.day}, ${date.availableSlots} slot tersedia',
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 96,
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.surfaceHigh,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  date.weekday,
                  maxLines: 1,
                  style: TextStyle(
                    color: selected ? AppColors.background : AppColors.outline,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                Text(
                  '${date.day}',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${date.availableSlots} Slot',
                  maxLines: 1,
                  style: TextStyle(
                    color: selected
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                    fontSize: 8,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateLegend extends StatelessWidget {
  const _DateLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
