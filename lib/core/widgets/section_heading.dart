import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AppSectionHeading extends StatelessWidget {
  const AppSectionHeading({
    super.key,
    required this.title,
    this.trailing,
    this.showIndicator = false,
  });

  final String title;
  final Widget? trailing;
  final bool showIndicator;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showIndicator) ...[
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
