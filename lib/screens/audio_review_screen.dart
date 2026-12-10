import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../services/voice_audio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/audio_waveform_bars.dart';

enum AudioReviewAction { submitted, rerecord, deleted }

class AudioReviewOutcome {
  const AudioReviewOutcome._({required this.action, this.uploadedSubmission});

  const AudioReviewOutcome.rerecord()
    : this._(action: AudioReviewAction.rerecord);

  const AudioReviewOutcome.deleted()
    : this._(action: AudioReviewAction.deleted);

  const AudioReviewOutcome.submitted(RecordedSubmission submission)
    : this._(
        action: AudioReviewAction.submitted,
        uploadedSubmission: submission,
      );

  final AudioReviewAction action;
  final RecordedSubmission? uploadedSubmission;
}

/// Audio Preview & Verification Screen ("ҮН КОШ — Аудио текшерүү") matching
/// stitch_design/_4/code.html, powered by `just_audio` playback and `ApiService.uploadRecording`.
class AudioReviewScreen extends StatefulWidget {
  const AudioReviewScreen({
    super.key,
    required this.phrase,
    required this.currentStep,
    required this.totalSteps,
    required this.durationSeconds,
    required this.wavFilePath,
    required this.repository,
    required this.speakerMetadata,
    this.waveformBars,
    this.compactWaveformBars = const [12, 18, 16, 20, 14, 18, 12, 16, 10, 12],
    this.playerService,
  });

  final VoicePhrase phrase;
  final int currentStep;
  final int totalSteps;
  final double durationSeconds;
  final String wavFilePath;
  final VoiceRepository repository;
  final Map<String, String> speakerMetadata;
  final List<double>? waveformBars;
  final List<double> compactWaveformBars;
  final VoiceAudioPlayerService? playerService;

  @override
  State<AudioReviewScreen> createState() => _AudioReviewScreenState();
}

class _AudioReviewScreenState extends State<AudioReviewScreen> {
  static const List<double> _defaultReviewBars = [
    16,
    28,
    40,
    24,
    44,
    32,
    20,
    36,
    44,
    28,
    40,
    24,
    32,
    20,
    36,
    16,
    24,
    12,
  ];

  static const List<String> _elderAgeOptions = ['60–70', '70–80', '80+'];
  static const List<String> _elderRegionOptions = [
    'Чүй',
    'Ысык-Көл',
    'Нарын',
    'Талас',
    'Ош',
    'Жалал-Абад',
    'Баткен',
  ];

  late final VoiceAudioPlayerService _player =
      widget.playerService ?? VoiceAudioDependencies.playerFactory();

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<VoicePlaybackState>? _stateSub;

  bool _isLoaded = false;
  bool _isPlaying = false;
  bool _isUploading = false;
  Duration _position = Duration.zero;
  late Duration _totalDuration = Duration(
    milliseconds: (widget.durationSeconds * 1000).round().clamp(100, 3600000),
  );

  String? _selectedElderAge;
  String? _selectedElderRegion;
  final TextEditingController _summaryController = TextEditingController();

  bool get _isInterview =>
      widget.phrase.category == VoiceTaskCategory.interview;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _positionSub = _player.positionStream.listen((pos) {
      if (!mounted) return;
      setState(() => _position = pos);
    });

    _durationSub = _player.durationStream.listen((dur) {
      if (!mounted || dur == null || dur.inMilliseconds <= 0) return;
      setState(() => _totalDuration = dur);
    });

    _stateSub = _player.playbackStateStream.listen((state) async {
      if (!mounted) return;
      if (state.isCompleted) {
        await _player.pause();
        await _player.seek(Duration.zero);
        if (!mounted) return;
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      } else {
        setState(() => _isPlaying = state.isPlaying);
      }
    });

    try {
      final loadedDuration = await _player.setFilePath(widget.wavFilePath);
      if (!mounted) return;
      setState(() {
        _isLoaded = true;
        if (loadedDuration != null && loadedDuration.inMilliseconds > 0) {
          _totalDuration = loadedDuration;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoaded = false);
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    _summaryController.dispose();
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    if (_isUploading) return;
    if (!_isLoaded) {
      try {
        final dur = await _player.setFilePath(widget.wavFilePath);
        if (dur != null && dur.inMilliseconds > 0) {
          _totalDuration = dur;
        }
        _isLoaded = true;
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Аудио файлды окуу мүмкүн эмес: $error')),
        );
        return;
      }
    }

    if (_isPlaying) {
      await _player.pause();
    } else {
      if (_position >= _totalDuration && _totalDuration.inMilliseconds > 0) {
        await _player.seek(Duration.zero);
      }
      await _player.play();
    }
  }

  Future<void> _seekToFraction(double fraction) async {
    if (!_isLoaded || _isUploading || _totalDuration.inMilliseconds <= 0) {
      return;
    }
    final targetMs = (_totalDuration.inMilliseconds * fraction).round();
    await _player.seek(Duration(milliseconds: targetMs));
  }

  Future<void> _discardOrRerecord(AudioReviewOutcome outcome) async {
    if (_isUploading) return;
    await _player.stop();
    if (!mounted) return;
    Navigator.of(context).pop(outcome);
  }

  Future<void> _uploadAndSubmit() async {
    if (_isUploading) return;
    await _player.stop();
    if (!mounted) return;

    setState(() => _isUploading = true);

    try {
      final uploaded = await widget.repository.submitRecording(
        wavFile: File(widget.wavFilePath),
        phrase: widget.phrase,
        durationSec: widget.durationSeconds,
        compactWaveformHeights: widget.compactWaveformBars,
        userName: widget.speakerMetadata['user_name'] ?? 'Нургуль Чоюбекова',
        department:
            widget.speakerMetadata['department'] ??
            'Маалыматтарды анализдөө бөлүмү',
        region: widget.speakerMetadata['region'] ?? 'Бишкек',
        gender: widget.speakerMetadata['gender'] ?? 'female',
        ageGroup: widget.speakerMetadata['ageGroup'] ?? '25-34',
        deviceInfo: widget.speakerMetadata['deviceInfo'],
        speakerAgeGroup: _isInterview ? _selectedElderAge : null,
        speakerRegion: _isInterview ? _selectedElderRegion : null,
        transcriptSummary: _isInterview ? _summaryController.text.trim() : null,
      );
      if (!mounted) return;
      Navigator.of(context).pop(AudioReviewOutcome.submitted(uploaded));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.messageKy)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Аудио жөнөтүүдө күтүлбөгөн ката кетти. Кайра аракет кылыңыз: $error',
          ),
        ),
      );
    }
  }

  String _formatTenths(Duration d) {
    final totalMs = d.inMilliseconds.clamp(0, 3599999);
    final mins = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final secs = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final tenths = (totalMs % 1000) ~/ 100;
    return '$mins:$secs.$tenths';
  }

  Widget _buildElderMetadataCard() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Маек тууралуу маалымат (ыктыярдуу)',
                  style: AppTypography.titleMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Text('Сүйлөөчүнүн жашы', style: AppTypography.labelMd),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _elderAgeOptions.map((age) {
              final isSelected = _selectedElderAge == age;
              return ChoiceChip(
                label: Text(
                  age,
                  style: AppTypography.labelSm.copyWith(
                    color: isSelected
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurface,
                  ),
                ),
                selected: isSelected,
                selectedColor: AppColors.primaryContainer,
                backgroundColor: AppColors.surfaceContainerLow,
                checkmarkColor: AppColors.primary,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.outlineVariant,
                ),
                onSelected: _isUploading
                    ? null
                    : (_) {
                        setState(() {
                          _selectedElderAge = isSelected ? null : age;
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 14),
          Text('Аймагы / Диалекти', style: AppTypography.labelMd),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _elderRegionOptions.map((reg) {
              final isSelected = _selectedElderRegion == reg;
              return ChoiceChip(
                label: Text(
                  reg,
                  style: AppTypography.labelSm.copyWith(
                    color: isSelected
                        ? AppColors.onPrimaryContainer
                        : AppColors.onSurface,
                  ),
                ),
                selected: isSelected,
                selectedColor: AppColors.primaryContainer,
                backgroundColor: AppColors.surfaceContainerLow,
                checkmarkColor: AppColors.primary,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.outlineVariant,
                ),
                onSelected: _isUploading
                    ? null
                    : (_) {
                        setState(() {
                          _selectedElderRegion = isSelected ? null : reg;
                        });
                      },
              );
            }).toList(),
          ),

          const SizedBox(height: 14),
          Text('Кыскача мазмуну', style: AppTypography.labelMd),
          const SizedBox(height: 8),
          TextField(
            key: const Key('interview_summary_input'),
            controller: _summaryController,
            enabled: !_isUploading,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Айтылган окуя жөнүндө кыскача жазып коюңуз...',
              hintStyle: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = _totalDuration.inMilliseconds;
    final progress = totalMs <= 0
        ? 0.0
        : (_position.inMilliseconds / totalMs).clamp(0.0, 1.0);
    final bars =
        widget.waveformBars != null && widget.waveformBars!.length == 18
        ? widget.waveformBars!
        : _defaultReviewBars;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageMargin,
                vertical: AppSpacing.gutterLg,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Header
                  Row(
                    children: [
                      InkWell(
                        onTap: _isUploading
                            ? null
                            : () => _discardOrRerecord(
                                const AudioReviewOutcome.rerecord(),
                              ),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Аудио текшерүү',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleLg,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.currentStep} / ${widget.totalSteps}',
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  // Main Preview Content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.gutterLg,
                      ),
                      child: Column(
                        children: [
                          // Compact Verification Status Banner
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusXl,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.hourglass_top_rounded,
                                  size: 20,
                                  color: AppColors.onSecondaryContainer,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Упайлар аудио текшерилгенден кийин кошулат (Текшерилүүдө)',
                                    style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onSecondaryContainer,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),

                          // Recorded Sentence Reference Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusXl,
                              ),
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
                                    Expanded(
                                      child: Text(
                                        _isInterview
                                            ? 'Маектин суроосу'
                                            : 'Окулган сүйлөм',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusFull,
                                        ),
                                      ),
                                      child: Text(
                                        '${widget.phrase.category.shortCode} · +${widget.phrase.points}',
                                        style: AppTypography.labelSm.copyWith(
                                          color: AppColors.onPrimaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterSm),
                                Text(
                                  widget.phrase.quotedText,
                                  style: AppTypography.titleLg,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterLg),

                          // Audio Waveform Timeline Player Card (driven by just_audio)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusXl,
                              ),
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
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Жазылган үн (WAV 16 кГц)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatTenths(_totalDuration),
                                      style: AppTypography.monoSm,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Row(
                                  children: [
                                    InkWell(
                                      key: const Key(
                                        'preview_play_pause_button',
                                      ),
                                      onTap: _togglePlayback,
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: 48,
                                        height: 48,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          _isPlaying
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          size: 26,
                                          color: AppColors.onPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: TimelineWaveformBars(
                                        heights: bars,
                                        progress: progress,
                                        barWidth: 4,
                                        maxHeight: 48,
                                        onSeekFraction: _seekToFraction,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatTenths(_position),
                                      key: const Key('preview_position_text'),
                                      style: AppTypography.monoSm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      _formatTenths(_totalDuration),
                                      style: AppTypography.monoSm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (_isInterview) ...[
                            const SizedBox(height: AppSpacing.gutterLg),
                            _buildElderMetadataCard(),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Bottom Three Actions: Delete (1fr), Re-record (1.35fr), and Primary Submit
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            flex: 100,
                            child: TextButton.icon(
                              onPressed: _isUploading
                                  ? null
                                  : () => _discardOrRerecord(
                                      const AudioReviewOutcome.deleted(),
                                    ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.errorContainer,
                                foregroundColor: AppColors.onErrorContainer,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Жок кылуу',
                                  maxLines: 1,
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            flex: 135,
                            child: TextButton.icon(
                              onPressed: _isUploading
                                  ? null
                                  : () => _discardOrRerecord(
                                      const AudioReviewOutcome.rerecord(),
                                    ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.surfaceContainer,
                                foregroundColor: AppColors.onSurface,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.replay_rounded, size: 18),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Кайра жаздыруу',
                                  maxLines: 1,
                                  style: AppTypography.labelMd,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          key: const Key('submit_recording_button'),
                          onPressed: _isUploading ? null : _uploadAndSubmit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.primary
                                .withValues(alpha: 0.75),
                            foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                          ),
                          icon: _isUploading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: AppColors.onPrimary,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 20),
                          label: Text(
                            _isUploading ? 'Жүктөлүүдө...' : 'Жөнөтүү',
                            style: AppTypography.labelLg.copyWith(
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
