import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Circular user avatar matching Stitch avatar tokens with brand tones,
/// optional border, and offline-safe Kyrgyz Cyrillic initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.tone = AvatarTone.emerald,
    this.borderColor,
    this.borderWidth = 0,
    this.useGradient = false,
  });

  final String initials;
  final double size;
  final AvatarTone tone;
  final Color? borderColor;
  final double borderWidth;
  final bool useGradient;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor) = switch (tone) {
      AvatarTone.emerald => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
      ),
      AvatarTone.gold => (
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
      ),
      AvatarTone.neutral => (AppColors.surfaceContainer, AppColors.onSurface),
      AvatarTone.vibrant => (AppColors.primary, AppColors.onPrimary),
    };

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: useGradient ? null : bgColor,
        gradient: useGradient ? AppColors.emblemGradient : null,
        border: borderColor != null && borderWidth > 0
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
        boxShadow: borderWidth > 0
            ? const [
                BoxShadow(
                  color: Color(0x12111827),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: AppTypography.labelMd.copyWith(
          fontSize: size * 0.33,
          color: useGradient ? AppColors.onPrimary : fgColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
