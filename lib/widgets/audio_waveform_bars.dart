import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// 18-bar Real-time Studio Audio Waveform Visualizer matching _3/code.html,
/// driven directly by live microphone amplitude heights.
class LiveStudioWaveform extends StatelessWidget {
  const LiveStudioWaveform({
    super.key,
    required this.barHeights,
    required this.isActive,
  });

  /// 18 bar heights in logical pixels (8.0 .. 56.0).
  final List<double> barHeights;
  final bool isActive;

  static const int barCount = 18;

  static const List<double> idleHeights = [
    10,
    14,
    20,
    14,
    24,
    18,
    28,
    22,
    16,
    24,
    20,
    14,
    22,
    16,
    12,
    18,
    14,
    10,
  ];

  static const List<bool> _isVibrantBar = [
    false,
    false,
    true,
    false,
    false,
    true,
    false,
    true,
    false,
    false,
    true,
    false,
    false,
    true,
    false,
    false,
    true,
    false,
  ];

  static const List<double> _opacities = [
    0.35,
    0.55,
    1.0,
    0.75,
    1.0,
    1.0,
    1.0,
    1.0,
    0.80,
    1.0,
    1.0,
    0.60,
    1.0,
    1.0,
    0.45,
    0.70,
    0.60,
    0.35,
  ];

  @override
  Widget build(BuildContext context) {
    final source = barHeights.length == barCount ? barHeights : idleHeights;

    return SizedBox(
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(barCount, (i) {
          final height = source[i].clamp(8.0, 56.0);
          final color = _isVibrantBar[i]
              ? AppColors.mbankVibrant
              : AppColors.primary;
          final alpha = isActive ? _opacities[i] : (_opacities[i] * 0.55);

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeOut,
              width: 6,
              height: height,
              decoration: BoxDecoration(
                color: color.withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Timeline Waveform Bars for Audio Review (_4/code.html) and History Cards (_7/code.html).
class TimelineWaveformBars extends StatelessWidget {
  const TimelineWaveformBars({
    super.key,
    required this.heights,
    required this.progress,
    this.barWidth = 4,
    this.maxHeight = 48,
    this.onSeekFraction,
  });

  final List<double> heights;
  final double progress;
  final double barWidth;
  final double maxHeight;
  final ValueChanged<double>? onSeekFraction;

  @override
  Widget build(BuildContext context) {
    final clampedProgress = progress.clamp(0.0, 1.0);
    final activeBars = (heights.length * clampedProgress).round();

    final row = SizedBox(
      height: maxHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(heights.length, (index) {
          final isPlayed = index < activeBars;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            width: barWidth,
            height: heights[index].clamp(6.0, maxHeight),
            decoration: BoxDecoration(
              color: isPlayed
                  ? AppColors.primary
                  : AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
          );
        }),
      ),
    );

    if (onSeekFraction == null) return row;

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            if (constraints.maxWidth <= 0) return;
            final fraction = (details.localPosition.dx / constraints.maxWidth)
                .clamp(0.0, 1.0);
            onSeekFraction!(fraction);
          },
          child: row,
        );
      },
    );
  }
}
