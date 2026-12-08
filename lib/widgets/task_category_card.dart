import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Interactive Task Category Card for STT ("Кыска фразалар (STT)") and TTS ("Текстти окуу (TTS)")
/// matching _2/code.html.
class TaskCategoryCard extends StatelessWidget {
  const TaskCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.isSelected = false,
  });

  final VoiceTaskCategory category;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final isStt = category == VoiceTaskCategory.stt;
    final iconBg = isStt
        ? AppColors.primaryContainer
        : AppColors.secondaryContainer;
    final iconFg = isStt ? AppColors.primary : AppColors.onSecondaryContainer;
    final rewardColor = isStt ? AppColors.primary : AppColors.secondary;

    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: isSelected
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D111827),
                blurRadius: 12,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                alignment: Alignment.center,
                child: Icon(category.icon, size: 24, color: iconFg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.title, style: AppTypography.titleMd),
                    const SizedBox(height: 2),
                    Text(
                      category.subtitle,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.rewardSummary,
                      style: AppTypography.labelSm.copyWith(color: rewardColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
