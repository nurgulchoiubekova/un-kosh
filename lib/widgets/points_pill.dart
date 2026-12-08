import 'package:material_ui/material_ui.dart';

import '../data/kyrgyz_phrases_data.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Approved & Pending Points Pill from _2/code.html ("1 240 упай" / "+45 текшерилүүдө").
class PointsPill extends StatelessWidget {
  const PointsPill({
    super.key,
    required this.approvedPoints,
    required this.pendingPoints,
    this.onTap,
  });

  final int approvedPoints;
  final int pendingPoints;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D111827),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: AppColors.mbankGold,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.stars_rounded,
                  size: 14,
                  color: AppColors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${formatSpaceThousands(approvedPoints)} упай',
                    style: AppTypography.labelMd.copyWith(height: 1.15),
                  ),
                  Text(
                    '+$pendingPoints текшерилүүдө',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.secondary,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
