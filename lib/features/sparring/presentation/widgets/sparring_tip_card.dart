import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class SparringTipCard extends StatelessWidget {
  const SparringTipCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.lightbulb_outline, color: AppColors.secondary),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.6,
                ),
                children: [
                  TextSpan(
                    text: 'Tips: ',
                    style: TextStyle(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text:
                        'Konfirmasi kesiapan lineup 2 jam sebelum kickoff untuk skor Fair Play > 95.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
