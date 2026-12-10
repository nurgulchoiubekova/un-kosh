import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'audio_waveform_bars.dart';

/// Submitted Audio Card for "Менин жаздырууларым" (_7/code.html).
class RecordingHistoryCard extends StatelessWidget {
  const RecordingHistoryCard({
    super.key,
    required this.submission,
    required this.isPlaying,
    required this.playbackProgress,
    required this.onTogglePlay,
    this.onRerecord,
  });

  final RecordedSubmission submission;
  final bool isPlaying;
  final double playbackProgress;
  final VoidCallback onTogglePlay;
  final VoidCallback? onRerecord;

  @override
  Widget build(BuildContext context) {
    final (statusBg, statusFg) = switch (submission.status) {
      RecordingVerificationStatus.needsRerecord => (
        AppColors.errorContainer,
        AppColors.onErrorContainer,
      ),
      RecordingVerificationStatus.pendingReview => (
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
      ),
      RecordingVerificationStatus.approved => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
      ),
    };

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    submission.category.historyBadgeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(submission.dateLabel, style: AppTypography.labelSm),
            ],
          ),
          const SizedBox(height: 12),
          Text(submission.quotedText, style: AppTypography.bodyMd),
          if (submission.speakerAgeGroup != null ||
              submission.speakerRegion != null ||
              (submission.transcriptSummary != null &&
                  submission.transcriptSummary!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            if (submission.speakerAgeGroup != null ||
                submission.speakerRegion != null)
              Text(
                [
                  if (submission.speakerAgeGroup != null)
                    'Жашы: ${submission.speakerAgeGroup}',
                  if (submission.speakerRegion != null)
                    'Аймагы: ${submission.speakerRegion}',
                ].join(' • '),
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (submission.transcriptSummary != null &&
                submission.transcriptSummary!.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                submission.transcriptSummary!,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            ),
            child: Row(
              children: [
                InkWell(
                  key: Key('history_play_${submission.id}'),
                  onTap: onTogglePlay,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 18,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TimelineWaveformBars(
                    heights: submission.waveformHeights,
                    progress: isPlaying
                        ? playbackProgress
                        : (submission.hasLocalAudio ? 0.0 : 0.4),
                    barWidth: 4,
                    maxHeight: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  submission.formattedDuration,
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (submission.reviewerNote != null &&
              submission.reviewerNote!.trim().isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color:
                    submission.status ==
                        RecordingVerificationStatus.needsRerecord
                    ? AppColors.errorContainer.withValues(alpha: 0.55)
                    : AppColors.primaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.rate_review_outlined,
                    size: 16,
                    color:
                        submission.status ==
                            RecordingVerificationStatus.needsRerecord
                        ? AppColors.onErrorContainer
                        : AppColors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Модератор: ${submission.reviewerNote}',
                      style: AppTypography.labelSm.copyWith(
                        color:
                            submission.status ==
                                RecordingVerificationStatus.needsRerecord
                            ? AppColors.onErrorContainer
                            : AppColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  ),
                  child: Text(
                    submission.status.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(color: statusFg),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              switch (submission.status) {
                RecordingVerificationStatus.needsRerecord => InkWell(
                  onTap: onRerecord,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      'Кайра жаздыруу',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                RecordingVerificationStatus.pendingReview => Text(
                  '+${submission.points} упай күтүлүүдө',
                  style: AppTypography.labelSm,
                ),
                RecordingVerificationStatus.approved => Text(
                  '+${submission.points} упай',
                  style: AppTypography.monoSm.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              },
            ],
          ),
        ],
      ),
    );
  }
}
