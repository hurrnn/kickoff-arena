import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_challenge.dart';
import 'challenge_detail_card.dart';

class ChallengePaymentCards extends StatelessWidget {
  const ChallengePaymentCards({
    super.key,
    required this.challengeStatus,
    required this.onConfirmPayment,
  });

  final SparringChallengeStatus challengeStatus;
  final VoidCallback onConfirmPayment;

  @override
  Widget build(BuildContext context) {
    final paymentsEnabled = challengeStatus == SparringChallengeStatus.accepted;

    return Column(
      children: [
        ChallengeDetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _PaymentStatusPill(
                    label: paymentsEnabled ? 'SIAP BAYAR' : 'TERKUNCI',
                    icon: paymentsEnabled
                        ? Icons.lock_open_outlined
                        : Icons.lock_outline,
                    color: paymentsEnabled
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                paymentsEnabled
                    ? 'Pilih QRIS, Virtual Account, atau E-Wallet'
                    : 'QRIS, Virtual Account, & E-Wallet',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ChallengeDetailCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Konfirmasi Pembayaran',
                      style: TextStyle(
                        color: AppColors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const _PaymentStatusPill(
                    label: 'MANUAL / BUKTI',
                    icon: null,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Sudah transfer atau bayar via pihak lapangan? Kirimkan bukti '
                'atau konfirmasi agar status sparring segera diverifikasi.',
                style: TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onConfirmPayment,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text(
                    'Konfirmasi Sudah Bayar',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentStatusPill extends StatelessWidget {
  const _PaymentStatusPill({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
