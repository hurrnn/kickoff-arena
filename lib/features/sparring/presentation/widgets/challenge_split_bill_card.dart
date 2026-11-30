import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_challenge.dart';
import 'challenge_detail_card.dart';

class ChallengeSplitBillCard extends StatelessWidget {
  const ChallengeSplitBillCard({super.key, required this.challenge});

  final SparringChallengeDetails challenge;

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pie_chart_outline,
                color: AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Transparansi Split-Bill',
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '50 : 50',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ShareAmount(
                  title: 'BAGIAN ANDA',
                  amount: challenge.challengerShare,
                  caption: '50% Total Tagihan',
                  titleColor: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ShareAmount(
                  title: 'BAGIAN LAWAN',
                  amount: challenge.opponentShare,
                  caption:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? 'Menunggu respon'
                      : 'Disetujui',
                  titleColor: AppColors.onSurfaceVariant,
                  captionColor:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? AppColors.warning
                      : AppColors.primary,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 11),
            child: Divider(height: 1, color: AppColors.surfaceHigh),
          ),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Biaya Lapangan',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                _formatRupiah(challenge.totalCost),
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primary,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Dana aman via Escrow • Pembayaran aktif setelah lawan setuju.',
                    style: TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareAmount extends StatelessWidget {
  const _ShareAmount({
    required this.title,
    required this.amount,
    required this.caption,
    required this.titleColor,
    this.captionColor = AppColors.onSurfaceVariant,
  });

  final String title;
  final int amount;
  final String caption;
  final Color titleColor;
  final Color captionColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _formatRupiah(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: captionColor, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

String _formatRupiah(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[index]);
  }
  return 'Rp $buffer';
}
