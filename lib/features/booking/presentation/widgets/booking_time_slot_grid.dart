import 'package:flutter/material.dart';

import '../../../../../core/widgets/section_heading.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../models/booking_models.dart';

class BookingTimeSlotGrid extends StatelessWidget {
  const BookingTimeSlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlots,
    required this.onSlotTap,
  });

  final List<BookingTimeSlot> slots;
  final Set<String> selectedSlots;
  final ValueChanged<BookingTimeSlot> onSlotTap;

  @override
  Widget build(BuildContext context) {
    final selectedCount = selectedSlots.length;
    return Column(
      children: [
        const AppSectionHeading(
          title: 'Slot Waktu Pertandingan',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, color: AppColors.primary, size: 13),
              SizedBox(width: 4),
              Text(
                'Malam Favorit',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: slots.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 82,
          ),
          itemBuilder: (context, index) {
            final slot = slots[index];
            final isSelected = selectedSlots.contains(slot.startTime);
            return _TimeSlotCard(
              slot: slot,
              selected: isSelected,
              selectedCount: selectedCount,
              onTap: () => onSlotTap(slot),
            );
          },
        ),
      ],
    );
  }
}

class _TimeSlotCard extends StatelessWidget {
  const _TimeSlotCard({
    required this.slot,
    required this.selected,
    required this.selectedCount,
    required this.onTap,
  });

  final BookingTimeSlot slot;
  final bool selected;
  final int selectedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unavailable = slot.status != BookingSlotStatus.available;
    final color = selected
        ? AppColors.background
        : unavailable
        ? AppColors.outline.withValues(alpha: 0.55)
        : AppColors.onSurface;
    final detail = switch (slot.status) {
      BookingSlotStatus.booked => 'Terpesan',
      BookingSlotStatus.opponentReserved => 'Spartan FC',
      BookingSlotStatus.locked => 'Terkunci',
      BookingSlotStatus.available when selected => 'Dipilih',
      BookingSlotStatus.available when slot.isPeak =>
        'Peak • ${_shortPrice(slot.price)}',
      BookingSlotStatus.available => 'Rp ${_shortPrice(slot.price)}',
    };
    final accent = switch (slot.status) {
      BookingSlotStatus.booked => const Color(0xFFE87383),
      BookingSlotStatus.opponentReserved => const Color(0xFFE8B4BA),
      BookingSlotStatus.locked => AppColors.outline.withValues(alpha: 0.45),
      BookingSlotStatus.available =>
        selected ? AppColors.onPrimary : AppColors.primary,
    };

    return Semantics(
      button: !unavailable,
      selected: selected,
      label:
          '${slot.startTime} sampai ${slot.endTime}, $detail, ${_formatPrice(slot.price)}',
      child: Material(
        color: selected
            ? AppColors.primary
            : unavailable
            ? AppColors.surface.withValues(alpha: 0.7)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: unavailable ? null : onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.surfaceHigh,
              ),
            ),
            child: Stack(
              children: [
                if (selected)
                  Positioned(
                    top: 0,
                    right: 2,
                    child: Icon(
                      Icons.check,
                      color: AppColors.onPrimary,
                      size: 14,
                    ),
                  ),
                if (slot.isPeak && !selected)
                  const Positioned(
                    top: 2,
                    right: 2,
                    child: Icon(
                      Icons.circle,
                      color: AppColors.primary,
                      size: 6,
                    ),
                  ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        slot.startTime,
                        style: TextStyle(
                          color: color,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        slot.endTime,
                        style: TextStyle(
                          color: color.withValues(alpha: 0.7),
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (slot.status == BookingSlotStatus.booked)
                            Icon(Icons.lock, color: accent, size: 9),
                          Flexible(
                            child: Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selected ? AppColors.onPrimary : accent,
                                fontSize:
                                    slot.status ==
                                        BookingSlotStatus.opponentReserved
                                    ? 8
                                    : 9,
                                fontWeight: FontWeight.w700,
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
          ),
        ),
      ),
    );
  }

  String _shortPrice(int price) {
    final thousands = price ~/ 1000;
    return '${thousands}rb';
  }

  String _formatPrice(int price) {
    final digits = price.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return 'Rp $formatted';
  }
}
