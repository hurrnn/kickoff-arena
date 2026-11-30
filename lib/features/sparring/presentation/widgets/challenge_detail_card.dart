import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class ChallengeDetailCard extends StatelessWidget {
  const ChallengeDetailCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:
            border ??
            Border.all(color: AppColors.outline.withValues(alpha: 0.12)),
      ),
      child: child,
    );
  }
}
