import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_challenge.dart';
import 'challenge_detail_card.dart';

class ChallengeStatusCard extends StatelessWidget {
  const ChallengeStatusCard({
    super.key,
    required this.challenge,
    required this.remainingTime,
  });

  final SparringChallengeDetails challenge;
  final String remainingTime;

  @override
  Widget build(BuildContext context) {
    final isWaiting =
        challenge.status == SparringChallengeStatus.waitingForOpponent;
    final statusColor = isWaiting ? AppColors.warning : AppColors.primary;

    return ChallengeDetailCard(
      border: Border.all(color: AppColors.outline.withValues(alpha: 0.12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, color: statusColor, size: 12),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isWaiting
                      ? 'MENUNGGU KONFIRMASI LAWAN'
                      : 'TANTANGAN DISETUJUI',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              if (isWaiting)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.timer_outlined,
                        color: AppColors.secondary,
                        size: 14,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        remainingTime,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isWaiting
                ? 'Undangan dan draf split-bill telah dikirimkan via WhatsApp ke '
                      '${challenge.opponentCaptain}.'
                : '${challenge.opponentCaptain} telah menyetujui tantangan '
                      'dan pembagian biaya.',
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
