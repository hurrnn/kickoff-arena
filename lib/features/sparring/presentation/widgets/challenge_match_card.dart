import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/sparring_challenge.dart';
import 'challenge_detail_card.dart';

class ChallengeMatchCard extends StatelessWidget {
  const ChallengeMatchCard({super.key, required this.challenge});

  final SparringChallengeDetails challenge;

  @override
  Widget build(BuildContext context) {
    return ChallengeDetailCard(
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'DUEL SPARRING 5V5',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Text(
                '#${challenge.challengeId}',
                style: const TextStyle(
                  color: AppColors.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.surfaceHigh),
          ),
          Row(
            children: [
              Expanded(
                child: _TeamSummary(
                  name: challenge.challengerName,
                  label: 'Penantang',
                  badge: 'KITA',
                  badgeColor: AppColors.primary,
                  badgeTextColor: AppColors.onPrimary,
                  initials: 'GM',
                  teamColor: const Color(0xFF08745C),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        'VS',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${challenge.durationHours} Jam',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _TeamSummary(
                  name: challenge.opponentName,
                  label: 'Lawan',
                  badge:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? 'WAIT'
                      : 'READY',
                  badgeColor:
                      challenge.status ==
                          SparringChallengeStatus.waitingForOpponent
                      ? AppColors.warning
                      : AppColors.primary,
                  badgeTextColor: AppColors.background,
                  initials: 'SF',
                  teamColor: const Color(0xFF315D18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.stadium_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        challenge.venue,
                        style: const TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      ' • ${challenge.floorType}',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.event_outlined,
                      color: AppColors.primary,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        challenge.schedule,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamSummary extends StatelessWidget {
  const _TeamSummary({
    required this.name,
    required this.label,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.initials,
    required this.teamColor,
  });

  final String name;
  final String label;
  final String badge;
  final Color badgeColor;
  final Color badgeTextColor;
  final String initials;
  final Color teamColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.surfaceHigh,
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: teamColor,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -3,
                bottom: -1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: badgeTextColor,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: AppColors.onSurfaceVariant,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
