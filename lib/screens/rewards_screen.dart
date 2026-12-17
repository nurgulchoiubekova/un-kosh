import 'package:material_ui/material_ui.dart';

import '../data/kyrgyz_phrases_data.dart';
import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Rewards Screen ("ҮН КОШ — Сыйлыктар") matching stitch_design/_6/code.html.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({
    super.key,
    required this.totalPoints,
    required this.pendingPoints,
    required this.streakDays,
    required this.onRedeemReward,
    this.submittedCount = 0,
    this.approvedCount = 0,
  });

  final int totalPoints;
  final int pendingPoints;
  final int streakDays;
  final int submittedCount;
  final int approvedCount;
  final ValueChanged<RewardItemModel> onRedeemReward;

  void _showContestRules(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radius2xl),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Айлык байге: AirPods Pro', style: AppTypography.headlineMd),
              const SizedBox(height: 12),
              Text(
                '• Ай ичинде эң көп тастыкталган кыргызча үн жазуусун кошкон Топ-3 катышуучу байгеге ээ болот.\n'
                '• Тактык көрсөткүчү 95% жогору болгон STT жана TTS аудиолор эсептелет.\n'
                '• Жыйынтык ар айдын акыркы жума күнү MBANK ички порталында жарыяланат.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                  ),
                  child: Text(
                    'Түшүнүктүү',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<AchievementBadgeModel> _buildAchievements() {
    final accuracyPercent = submittedCount > 0
        ? ((approvedCount / submittedCount) * 100).round().clamp(0, 100)
        : 0;
    final goldenUnlocked = submittedCount >= 100;
    final accuracyUnlocked = approvedCount >= 10 && accuracyPercent >= 95;
    final marathonUnlocked = streakDays >= 14;

    return <AchievementBadgeModel>[
      AchievementBadgeModel(
        title: 'Алтын Үн',
        subtitle: goldenUnlocked ? '100+ үн' : '$submittedCount / 100 үн',
        icon: Icons.graphic_eq_rounded,
        isUnlocked: goldenUnlocked,
        tone: goldenUnlocked ? AvatarTone.gold : AvatarTone.neutral,
        progress: goldenUnlocked
            ? null
            : (submittedCount / 100).clamp(0.0, 1.0),
      ),
      AchievementBadgeModel(
        title: 'Тактык Чебери',
        subtitle: submittedCount > 0 ? '$accuracyPercent% тактык' : '0% тактык',
        icon: Icons.verified_rounded,
        isUnlocked: accuracyUnlocked,
        tone: accuracyUnlocked ? AvatarTone.emerald : AvatarTone.neutral,
        progress: accuracyUnlocked
            ? null
            : (submittedCount > 0
                  ? (approvedCount / submittedCount).clamp(0.0, 1.0)
                  : 0.0),
      ),
      AchievementBadgeModel(
        title: 'Марафончу',
        subtitle: marathonUnlocked ? '14+ күн' : '$streakDays / 14 күн',
        icon: Icons.bolt_rounded,
        isUnlocked: marathonUnlocked,
        tone: marathonUnlocked ? AvatarTone.emerald : AvatarTone.neutral,
        progress: marathonUnlocked ? null : (streakDays / 14).clamp(0.0, 1.0),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final achievements = _buildAchievements();
    final unlockedCount = achievements.where((b) => b.isUnlocked).length;
    final rewards = KyrgyzPhrasesData.rewards;

    return SingleChildScrollView(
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
          // Page Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Сыйлыктар',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineLg,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 16,
                        color: AppColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '$streakDays күн катары менен',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Top Summary Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.bannerGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x36009C4D),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Топтолгон упай',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.primaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${formatCommaThousands(totalPoints)} упай',
                            style: AppTypography.displayLgMobile.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.mbankGold,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.stars_rounded,
                        size: 22,
                        color: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.hourglass_top_rounded,
                        size: 18,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$pendingPoints упай текшерилүүдө',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Section 1: Жетишкендиктер (Achievement Badges)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Жетишкендиктер', style: AppTypography.titleMd),
              Text(
                '$unlockedCount / ${achievements.length} ачылды',
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < achievements.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.gutterSm),
                  Expanded(child: _AchievementCard(badge: achievements[i])),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.gutterLg),

          // Section 2: Сыйлыктар жана Бонустар
          Text('Сыйлыктар жана Бонустар', style: AppTypography.titleMd),
          const SizedBox(height: AppSpacing.gutterMd),

          for (var i = 0; i < rewards.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.gutterMd),
            _RewardActionCard(
              item: rewards[i],
              onAction: () {
                if (rewards[i].isPrimaryAction) {
                  onRedeemReward(rewards[i]);
                } else {
                  _showContestRules(context);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.badge});

  final AchievementBadgeModel badge;

  @override
  Widget build(BuildContext context) {
    final (circleBg, circleFg) = switch (badge.tone) {
      AvatarTone.gold => (
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
      ),
      AvatarTone.emerald => (AppColors.primaryContainer, AppColors.primary),
      _ => (AppColors.surfaceContainer, AppColors.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.all(12),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(badge.icon, size: 22, color: circleFg),
          ),
          const SizedBox(height: 8),
          Text(
            badge.title,
            textAlign: TextAlign.center,
            style: AppTypography.labelMd.copyWith(
              color: badge.isUnlocked
                  ? AppColors.onSurface
                  : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (badge.progress != null)
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  child: LinearProgressIndicator(
                    value: badge.progress,
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceContainer,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(badge.subtitle, style: AppTypography.labelSm),
              ],
            )
          else
            Text(
              badge.subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.labelSm.copyWith(color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}

class _RewardActionCard extends StatelessWidget {
  const _RewardActionCard({required this.item, required this.onAction});

  final RewardItemModel item;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final iconBg = item.isPrimaryAction
        ? AppColors.primaryContainer
        : AppColors.secondaryContainer;
    final iconFg = item.isPrimaryAction
        ? AppColors.primary
        : AppColors.onSecondaryContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                alignment: Alignment.center,
                child: Icon(item.icon, size: 22, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppTypography.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                item.badgeText,
                style: item.isPrimaryAction
                    ? AppTypography.monoSm.copyWith(color: AppColors.primary)
                    : AppTypography.labelSm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                backgroundColor: item.isPrimaryAction
                    ? AppColors.primary
                    : AppColors.surfaceContainer,
                foregroundColor: item.isPrimaryAction
                    ? AppColors.onPrimary
                    : AppColors.onSurface,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
              child: Text(
                item.actionLabel,
                style: AppTypography.labelMd.copyWith(
                  color: item.isPrimaryAction
                      ? AppColors.onPrimary
                      : AppColors.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
