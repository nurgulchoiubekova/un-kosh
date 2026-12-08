import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/brand_logo_illustration.dart';

/// Welcome / Onboarding screen matching stitch_design/_1/code.html ("ҮН КОШ — Кош келиңиз").
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onStart,
    this.showCloseButton = false,
  });

  final VoidCallback onStart;
  final bool showCloseButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            color: AppColors.surfaceContainerLowest,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.gutterXl),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight - AppSpacing.gutterXl * 2)
                                .clamp(0.0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Top Brand Header: ҮН КОШ connected to MBANK visual style
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.gutterSm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const UnKoshBrandEmblem(size: 44),
                                      const SizedBox(
                                        width: AppSpacing.gutterMd,
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'ҮН КОШ',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.titleLg,
                                            ),
                                            Text(
                                              'MBANK · Кыргызча үн AI',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.labelSm,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusFull,
                                        ),
                                      ),
                                      child: Text(
                                        'AI Долбоор',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                    if (showCloseButton) ...[
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: () =>
                                            Navigator.of(context).maybePop(),
                                        icon: const Icon(Icons.close_rounded),
                                        tooltip: 'Жабуу',
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Center Abstract Soundwave Illustration
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.gutterXl,
                            ),
                            child: SoundwaveHeroIllustration(),
                          ),

                          // Bottom Copy & Primary CTA
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterSm,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Кыргыз тилинин келечегине үнүңдү кош!',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.displayLgMobile,
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Text(
                                  'Кыска сүйлөмдөрдү окуп жаздырыңыз, кыргызча жасалма интеллектти өнүктүрүп, MBANK бонустарын топтоңуз.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyLg.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterXl),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: onStart,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: AppColors.onPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusMd,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Баштоо',
                                          style: AppTypography.labelLg.copyWith(
                                            color: AppColors.onPrimary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Text(
                                  'Бардык үн жазуулары анонимдүү түрдө сакталат',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.labelSm,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
