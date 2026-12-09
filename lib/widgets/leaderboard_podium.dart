import 'package:material_ui/material_ui.dart';

import '../data/kyrgyz_phrases_data.dart';
import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'user_avatar.dart';

/// Top-3 Podium Card matching _5/code.html (supports 1, 2, or 3+ active contributors).
class LeaderboardPodiumCard extends StatelessWidget {
  const LeaderboardPodiumCard({
    super.key,
    required this.first,
    this.second,
    this.third,
  });

  final LeaderboardEntry first;
  final LeaderboardEntry? second;
  final LeaderboardEntry? third;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D111827),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: second != null
                ? _PodiumColumn(
                    entry: second!,
                    avatarSize: 56,
                    borderColor: AppColors.outlineVariant,
                    badgeBg: AppColors.surfaceContainerHigh,
                    badgeFg: AppColors.onSurface,
                    isChampion: false,
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PodiumColumn(
                entry: first,
                avatarSize: 72,
                borderColor: AppColors.mbankGold,
                badgeBg: AppColors.mbankGold,
                badgeFg: AppColors.onSecondaryContainer,
                isChampion: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: third != null
                ? _PodiumColumn(
                    entry: third!,
                    avatarSize: 56,
                    borderColor: AppColors.secondaryContainer,
                    badgeBg: AppColors.secondaryContainer,
                    badgeFg: AppColors.onSecondaryContainer,
                    isChampion: false,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.entry,
    required this.avatarSize,
    required this.borderColor,
    required this.badgeBg,
    required this.badgeFg,
    required this.isChampion,
  });

  final LeaderboardEntry entry;
  final double avatarSize;
  final Color borderColor;
  final Color badgeBg;
  final Color badgeFg;
  final bool isChampion;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isChampion) ...[
          const Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.mbankGold,
            size: 24,
          ),
          const SizedBox(height: 4),
        ],
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            UserAvatar(
              initials: entry.initials,
              size: avatarSize,
              tone: entry.avatarTone,
              borderColor: borderColor,
              borderWidth: isChampion ? 3 : 2,
            ),
            Positioned(
              bottom: -6,
              child: Container(
                width: isChampion ? 24 : 20,
                height: isChampion ? 24 : 20,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.surfaceContainerLowest,
                    width: isChampion ? 2 : 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${entry.rank}',
                  style: AppTypography.labelSm.copyWith(
                    color: badgeFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          entry.shortName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: isChampion ? AppTypography.titleMd : AppTypography.labelMd,
        ),
        const SizedBox(height: 2),
        Text('${entry.recordingsCount} үн', style: AppTypography.labelSm),
        const SizedBox(height: 2),
        Text(
          formatSpaceThousands(entry.points),
          style: AppTypography.monoSm.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }
}

/// Contributor list item (Ranks 4–10) from _5/code.html.
class LeaderboardContributorTile extends StatelessWidget {
  const LeaderboardContributorTile({super.key, required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A111827),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '${entry.rank}',
              textAlign: TextAlign.center,
              style: AppTypography.labelMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(
            initials: entry.initials,
            size: 36,
            tone: entry.avatarTone,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd,
                ),
                Text(
                  '${entry.recordingsCount} жаздыруу',
                  style: AppTypography.labelSm,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${formatSpaceThousands(entry.points)} упай',
            style: AppTypography.monoSm,
          ),
        ],
      ),
    );
  }
}

/// Sticky Highlighted Current User Rank Card from _5/code.html
/// ("Сиз — 5-орун • 142 жаздыруу • 1,420 упай").
class StickyCurrentUserRankCard extends StatelessWidget {
  const StickyCurrentUserRankCard({
    super.key,
    required this.rank,
    required this.recordingsCount,
    required this.points,
    this.userInitials = 'НЧ',
  });

  final int rank;
  final int recordingsCount;
  final int points;
  final String userInitials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x42009C4D),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          UserAvatar(
            initials: userInitials,
            size: 36,
            tone: AvatarTone.gold,
            borderColor: AppColors.onPrimary,
            borderWidth: 2,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              rank > 0
                  ? 'Сиз — $rank-орун • $recordingsCount жаздыруу • ${formatCommaThousands(points)} упай'
                  : 'Сиз — орунда жоксуз • $recordingsCount жаздыруу • ${formatCommaThousands(points)} упай',
              style: AppTypography.labelMd.copyWith(color: AppColors.onPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
