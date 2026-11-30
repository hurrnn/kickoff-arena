import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class SparringFeedHeader extends StatelessWidget {
  const SparringFeedHeader({
    super.key,
    required this.teamInitials,
    required this.onNotificationsTap,
  });

  final String teamInitials;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.sports_soccer,
                  color: AppColors.primary,
                  size: 23,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'FEED SPARRING',
                    style: TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onNotificationsTap,
                  tooltip: 'Notifikasi',
                  icon: const Icon(
                    Icons.notifications_none,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                CircleAvatar(
                  radius: 15,
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  child: Text(
                    teamInitials,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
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
