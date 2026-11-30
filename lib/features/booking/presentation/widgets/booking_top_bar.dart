import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class BookingTopBar extends StatelessWidget {
  const BookingTopBar({
    super.key,
    required this.onBack,
    required this.onInformation,
    required this.onNotifications,
  });

  final VoidCallback onBack;
  final VoidCallback onInformation;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 68,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _CircleActionButton(
                icon: Icons.arrow_back,
                label: 'Kembali',
                onPressed: onBack,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APEX FUTSAL ARENA',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Booking Lapangan',
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleActionButton(
                icon: Icons.info_outline,
                label: 'Informasi booking',
                onPressed: onInformation,
              ),
              const SizedBox(width: 8),
              _CircleActionButton(
                icon: Icons.notifications_none,
                label: 'Notifikasi',
                onPressed: onNotifications,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      constraints: const BoxConstraints.tightFor(width: 38, height: 38),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        side: BorderSide(color: AppColors.outline.withValues(alpha: 0.3)),
      ),
      icon: Icon(icon, size: 19),
    );
  }
}
