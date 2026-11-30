import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class VenueInformationCard extends StatelessWidget {
  const VenueInformationCard({super.key, required this.onChangeVenue});

  final VoidCallback onChangeVenue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.surfaceHigh),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _tag(
                'VINYL PRO',
                color: AppColors.primary,
                background: AppColors.primary.withValues(alpha: 0.1),
                borderColor: AppColors.primary.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 6),
              _tag(
                'Standar FIFA',
                color: AppColors.onSurfaceVariant,
                background: AppColors.surfaceHigh,
                borderColor: AppColors.surfaceHighest,
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onChangeVenue,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  foregroundColor: AppColors.onSurface,
                  side: const BorderSide(color: AppColors.surfaceHighest),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.keyboard_arrow_down, size: 16),
                label: const Text(
                  'Ganti',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Futsal 35',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Rp 100.000',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                ' / jam',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.surfaceHigh),
          ),
          const Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _VenueFeature(icon: Icons.bolt, label: 'AC & Lampu LED 600 Lux'),
              _VenueFeature(
                icon: Icons.videocam_outlined,
                label: 'Live Streaming Ready',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(
    String label, {
    required Color color,
    required Color background,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _VenueFeature extends StatelessWidget {
  const _VenueFeature({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 15),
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
