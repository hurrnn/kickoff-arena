import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/utils/team_identity.dart';

class UpcomingMatchCard extends StatelessWidget {
  const UpcomingMatchCard({
    super.key,
    required this.teamName,
    required this.onOpenLineup,
    required this.onShareTap,
  });

  final String teamName;
  final VoidCallback onOpenLineup;
  final VoidCallback onShareTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.stadium_outlined,
                color: AppColors.primary,
                size: 17,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Apex Arena Court 2  •  Interlock',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Text(
                  'DP LUNAS',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.surfaceHighest),
          ),
          Row(
            children: [
              Expanded(
                child: _MatchTeam(
                  initials: teamInitials(teamName),
                  teamName: teamName,
                  homeStatus: 'KANDANG',
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: const Text(
                  'VS',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Expanded(
                child: _MatchTeam(
                  initials: 'RP',
                  teamName: 'Rajawali Putih',
                  homeStatus: 'TANDANG',
                  alignment: CrossAxisAlignment.end,
                  accentColor: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onOpenLineup,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(
                    Icons.confirmation_number_outlined,
                    size: 18,
                  ),
                  label: const Text(
                    'Buka Tiket & Lineup',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  onPressed: onShareTap,
                  tooltip: 'Bagikan pertandingan',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceHigh,
                    foregroundColor: AppColors.onSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.near_me_outlined, size: 19),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatchTeam extends StatelessWidget {
  const _MatchTeam({
    required this.initials,
    required this.teamName,
    required this.homeStatus,
    required this.alignment,
    this.accentColor = AppColors.primary,
  });

  final String initials;
  final String teamName;
  final String homeStatus;
  final CrossAxisAlignment alignment;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isHome = alignment == CrossAxisAlignment.start;
    final badge = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline.withValues(alpha: 0.2)),
      ),
      child: Text(
        initials,
        style: TextStyle(
          color: accentColor,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final details = Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            teamName,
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
            homeStatus,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 9,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    return Row(
      children: isHome
          ? [badge, const SizedBox(width: 8), details]
          : [details, const SizedBox(width: 8), badge],
    );
  }
}
