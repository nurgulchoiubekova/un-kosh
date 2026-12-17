import 'package:material_ui/material_ui.dart';

import '../data/kyrgyz_phrases_data.dart';
import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/points_pill.dart';
import '../widgets/task_category_card.dart';
import '../widgets/user_avatar.dart';

/// Home Screen ("Башкы бет") matching stitch_design/_2/code.html.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.userDisplayName,
    required this.userInitials,
    required this.approvedPoints,
    required this.pendingPoints,
    required this.completedToday,
    required this.dailyTarget,
    required this.topThreeLeaderboard,
    required this.isLeaderboardLoading,
    this.serverWarningMessage,
    this.onRetryServer,
    this.onRefresh,
    required this.onSelectCategory,
    required this.onOpenAllTasks,
    required this.onOpenLeaderboard,
    required this.onOpenRewards,
  });

  final String userDisplayName;
  final String userInitials;
  final int approvedPoints;
  final int pendingPoints;
  final int completedToday;
  final int dailyTarget;
  final List<LeaderboardEntry> topThreeLeaderboard;
  final bool isLeaderboardLoading;
  final String? serverWarningMessage;
  final VoidCallback? onRetryServer;
  final Future<void> Function()? onRefresh;
  final ValueChanged<VoiceTaskCategory> onSelectCategory;
  final VoidCallback onOpenAllTasks;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onOpenRewards;

  @override
  Widget build(BuildContext context) {
    final topThree = topThreeLeaderboard.take(3).toList();

    final scrollView = SingleChildScrollView(
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Greeting & Points Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    UserAvatar(
                      initials: userInitials,
                      size: 44,
                      useGradient: true,
                      borderColor: AppColors.surfaceContainerLowest,
                      borderWidth: 2,
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Салам!', style: AppTypography.headlineMd),
                          Text(
                            userDisplayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              PointsPill(
                approvedPoints: approvedPoints,
                pendingPoints: pendingPoints,
                onTap: onOpenRewards,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          if (serverWarningMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 18,
                    color: AppColors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      serverWarningMessage!,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  if (onRetryServer != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onRetryServer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          'Кайра',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gutterLg),
          ],

          // Contribution Progress Card
          DailyProgressCard(
            completedCount: completedToday,
            targetCount: dailyTarget,
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Task Categories Section ("Тапшырмалар" / "Тандаңыз")
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Тапшырмалар', style: AppTypography.titleMd),
              InkWell(
                onTap: onOpenAllTasks,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: Text(
                    'Тандаңыз',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TaskCategoryCard(
            category: VoiceTaskCategory.stt,
            onTap: () => onSelectCategory(VoiceTaskCategory.stt),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TaskCategoryCard(
            category: VoiceTaskCategory.tts,
            onTap: () => onSelectCategory(VoiceTaskCategory.tts),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Weekly Leaderboard Preview Card ("Апталык рейтинг")
          Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Апталык рейтинг', style: AppTypography.titleMd),
                    InkWell(
                      onTap: onOpenLeaderboard,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Text(
                          'Баары',
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                if (isLeaderboardLoading && topThree.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  )
                else if (topThree.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Азырынча рейтинг бош. Биринчи болуп үн жаздырып, 1-орунга чыгыңыз!',
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < topThree.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.gutterMd),
                    _PreviewRankRow(entry: topThree[i]),
                  ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onRefresh == null) return scrollView;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh!,
      child: scrollView,
    );
  }
}

class _PreviewRankRow extends StatelessWidget {
  const _PreviewRankRow({required this.entry});

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final isFirst = entry.rank == 1;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: 20,
                child: Text(
                  '${entry.rank}',
                  textAlign: TextAlign.center,
                  style: AppTypography.labelMd.copyWith(
                    color: isFirst
                        ? AppColors.secondary
                        : AppColors.onSurfaceVariant,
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
                child: Text(
                  entry.shortName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMd,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${formatSpaceThousands(entry.points)} упай',
          style: AppTypography.monoSm.copyWith(
            color: isFirst ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
