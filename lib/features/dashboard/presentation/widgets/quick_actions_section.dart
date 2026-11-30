import 'package:flutter/material.dart';

import '../../../../../core/widgets/section_heading.dart';
import '../../../../../core/theme/app_theme.dart';

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({
    super.key,
    required this.rosterCount,
    required this.onActionTap,
  });

  final int rosterCount;
  final ValueChanged<String> onActionTap;

  static const _actions = [
    _QuickActionData(
      title: 'Sewa Lapangan',
      subtitle: 'Booking jadwal arena',
      icon: Icons.event_available_outlined,
      color: AppColors.primary,
    ),
    _QuickActionData(
      title: 'Cari Sparring',
      subtitle: 'Jelajahi lawan tanding',
      icon: Icons.sports_soccer,
      color: AppColors.secondary,
    ),
    _QuickActionData(
      title: 'Buat Tantangan',
      subtitle: 'Buka match terbuka',
      icon: Icons.sports_kabaddi,
      color: AppColors.primary,
    ),
    _QuickActionData(
      title: 'Roster Pemain',
      subtitle: '14 anggota terdaftar',
      icon: Icons.groups_outlined,
      color: AppColors.onSurfaceVariant,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppSectionHeading(
          title: 'Aksi Cepat Kapten',
          trailing: Text(
            'Menu Utama',
            style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 11),
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _actions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) {
            final action = _actions[index];
            return _QuickActionCard(
              data: action,
              subtitle: action.title == 'Roster Pemain'
                  ? '$rosterCount anggota terdaftar'
                  : action.subtitle,
              onTap: () => onActionTap(action.title),
            );
          },
        ),
      ],
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.data,
    required this.subtitle,
    required this.onTap,
  });

  final _QuickActionData data;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AppColors.outline.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, color: data.color, size: 19),
              ),
              const Spacer(),
              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
