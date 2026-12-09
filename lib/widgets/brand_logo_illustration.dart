import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// MBANK-inspired emerald-to-vibrant 44x44 emblem with gold + white M/wave motif
/// from _1/code.html.
class UnKoshBrandEmblem extends StatelessWidget {
  const UnKoshBrandEmblem({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.emblemGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22009C4D),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.6, size * 0.6),
          painter: _EmblemBarsPainter(),
        ),
      ),
    );
  }
}

class _EmblemBarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 28.0;
    final sy = size.height / 28.0;

    final goldPaint = Paint()..color = AppColors.mbankGold;
    final whitePaint = Paint()..color = Colors.white;
    final softWhitePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.90);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4 * sx, 8 * sy, 4.5 * sx, 12 * sy),
        Radius.circular(2.25 * sx),
      ),
      goldPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(11.5 * sx, 4 * sy, 4.5 * sx, 20 * sy),
        Radius.circular(2.25 * sx),
      ),
      whitePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(19 * sx, 9 * sy, 4.5 * sx, 11 * sy),
        Radius.circular(2.25 * sx),
      ),
      softWhitePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Center abstract soundwave illustration from _1/code.html with concentric
/// acoustic rings, 13 MBANK emerald/vibrant/gold bars, and "STT & TTS" pill.
class SoundwaveHeroIllustration extends StatelessWidget {
  const SoundwaveHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radius2xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer concentric acoustic ring (w-64 = 256)
              Container(
                width: 256,
                height: 256,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryContainer,
                    width: 1.5,
                  ),
                ),
              ),
              // Middle ring (w-48 = 192)
              Container(
                width: 192,
                height: 192,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryContainer.withValues(alpha: 0.70),
                ),
              ),
              // Inner gold glow ring (w-32 = 128)
              Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldContainer.withValues(alpha: 0.60),
                ),
              ),
              // 13-bar SVG soundwave equivalent
              const CustomPaint(
                size: Size(240, 160),
                painter: _HeroSoundwavePainter(),
              ),
              // Floating STT & TTS pill
              Positioned(
                right: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14111827),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.mbankVibrant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'STT & TTS',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSoundwavePainter extends CustomPainter {
  const _HeroSoundwavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 240.0;
    final sy = size.height / 160.0;

    final bars = <_WaveBarSpec>[
      _WaveBarSpec(16, 68, 8, 24, 4, AppColors.mbankEmerald, 0.25),
      _WaveBarSpec(32, 54, 8, 52, 4, AppColors.mbankEmerald, 0.45),
      _WaveBarSpec(48, 38, 8, 84, 4, AppColors.mbankVibrant, 0.70),
      _WaveBarSpec(64, 24, 8, 112, 4, AppColors.primary, 1.0),
      _WaveBarSpec(80, 46, 8, 68, 4, AppColors.mbankGold, 1.0),
      _WaveBarSpec(96, 16, 10, 128, 5, AppColors.primary, 1.0),
      _WaveBarSpec(114, 30, 10, 100, 5, AppColors.mbankVibrant, 1.0),
      _WaveBarSpec(132, 12, 10, 136, 5, AppColors.mbankEmerald, 1.0),
      _WaveBarSpec(150, 42, 8, 76, 4, AppColors.mbankGold, 1.0),
      _WaveBarSpec(166, 26, 8, 108, 4, AppColors.primary, 1.0),
      _WaveBarSpec(182, 44, 8, 72, 4, AppColors.mbankVibrant, 0.75),
      _WaveBarSpec(198, 58, 8, 44, 4, AppColors.mbankEmerald, 0.45),
      _WaveBarSpec(214, 68, 8, 24, 4, AppColors.mbankEmerald, 0.25),
    ];

    final paint = Paint();
    for (final bar in bars) {
      paint.color = bar.color.withValues(alpha: bar.opacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            bar.x * sx,
            bar.y * sy,
            bar.width * sx,
            bar.height * sy,
          ),
          Radius.circular(bar.radius * sx),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaveBarSpec {
  const _WaveBarSpec(
    this.x,
    this.y,
    this.width,
    this.height,
    this.radius,
    this.color,
    this.opacity,
  );

  final double x;
  final double y;
  final double width;
  final double height;
  final double radius;
  final Color color;
  final double opacity;
}
