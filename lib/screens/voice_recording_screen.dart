import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../services/voice_audio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/audio_waveform_bars.dart';
import 'audio_review_screen.dart';
import 'submission_success_screen.dart';

enum StudioRecordPhase { idle, recording, paused }

/// Voice Recording Studio Screen ("ҮН КОШ — Үн жаздыруу") matching stitch_design/_3/code.html,
/// fetching prompts via [VoiceRepository] / `ApiService.fetchPrompts` and recording 16kHz Mono WAV.
class VoiceRecordingScreen extends StatefulWidget {
  const VoiceRecordingScreen({
    super.key,
    required this.category,
    required this.repository,
    required this.speakerMetadata,
    required this.onSubmissionUploaded,
    this.initialIndex = 3,
    this.onNavigateToDashboard,
    this.onNavigateToMyRecordings,
    this.recorderService,
  });

  final VoiceTaskCategory category;
  final VoiceRepository repository;
  final Map<String, String> speakerMetadata;
  final ValueChanged<RecordedSubmission> onSubmissionUploaded;
  final int initialIndex;
  final VoidCallback? onNavigateToDashboard;
  final VoidCallback? onNavigateToMyRecordings;
  final VoiceAudioRecorderService? recorderService;

  @override
  State<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends State<VoiceRecordingScreen> {
  late final VoiceAudioRecorderService _recorder =
      widget.recorderService ?? VoiceAudioDependencies.recorderFactory();

  List<VoicePhrase> _phrases = const <VoicePhrase>[];
  bool _isLoadingPrompts = true;
  String? _loadErrorMessage;

  int _currentIndex = 0;
  StudioRecordPhase _phase = StudioRecordPhase.idle;
  String? _activeWavPath;
  bool _submittedCurrentFile = false;

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _uiTimer;
  StreamSubscription<Amplitude>? _amplitudeSub;

  List<double> _liveBars = List<double>.of(LiveStudioWaveform.idleHeights);
  final List<double> _capturedNormalizedSamples = <double>[];

  @override
  void initState() {
    super.initState();
    _loadPrompts();
  }

  Future<void> _loadPrompts({bool forceRefresh = false}) async {
    setState(() {
      _isLoadingPrompts = true;
      _loadErrorMessage = null;
    });

    try {
      final fetched = await widget.repository.getPrompts(
        widget.category,
        forceRefresh: forceRefresh,
      );
      if (!mounted) return;
      if (fetched.isEmpty) {
        setState(() {
          _phrases = const <VoicePhrase>[];
          _isLoadingPrompts = false;
          _loadErrorMessage = 'Бул категорияда сүйлөмдөр табылган жок.';
        });
        return;
      }
      setState(() {
        _phrases = fetched;
        _currentIndex = widget.initialIndex.clamp(0, fetched.length - 1);
        _isLoadingPrompts = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoadingPrompts = false;
        _loadErrorMessage = error.messageKy;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.messageKy)));
    } catch (error) {
      if (!mounted) return;
      const msg = 'Тапшырмаларды жүктөөдө ката кетти. Кайра аракет кылыңыз.';
      setState(() {
        _isLoadingPrompts = false;
        _loadErrorMessage = msg;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$msg ($error)')));
    }
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _amplitudeSub?.cancel();
    final unsubmittedPath = _submittedCurrentFile ? null : _activeWavPath;
    unawaited(_cleanupRecorder(unsubmittedPath));
    super.dispose();
  }

  Future<void> _cleanupRecorder(String? fileToDelete) async {
    try {
      if (_phase != StudioRecordPhase.idle) {
        await _recorder.stop();
      }
      if (fileToDelete != null) {
        await _recorder.deleteRecordingFile(fileToDelete);
      }
    } finally {
      await _recorder.dispose();
    }
  }

  double get _elapsedSeconds => _stopwatch.elapsedMilliseconds / 1000.0;

  static const Duration _interviewMaxDuration = Duration(minutes: 3);

  bool get _isInterview => widget.category == VoiceTaskCategory.interview;

  String _formatTenths(Duration elapsed) {
    final totalMs = elapsed.inMilliseconds;
    final mins = (totalMs ~/ 60000).toString().padLeft(2, '0');
    final secs = ((totalMs % 60000) ~/ 1000).toString().padLeft(2, '0');
    final tenths = (totalMs % 1000) ~/ 100;
    return '$mins:$secs.$tenths';
  }

  String _formatInterviewTimer(Duration elapsed) {
    final clampedSeconds = elapsed.inSeconds.clamp(
      0,
      _interviewMaxDuration.inSeconds,
    );
    final mins = (clampedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (clampedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs / 03:00';
  }

  void _startUiClock() {
    _uiTimer?.cancel();
    _uiTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted || _phase != StudioRecordPhase.recording) return;
      if (_isInterview && _stopwatch.elapsed >= _interviewMaxDuration) {
        unawaited(_stopAndOpenReview());
        return;
      }
      setState(() {});
    });
  }

  void _resetStudioState() {
    _uiTimer?.cancel();
    unawaited(_amplitudeSub?.cancel());
    _amplitudeSub = null;
    _stopwatch
      ..stop()
      ..reset();
    _activeWavPath = null;
    _submittedCurrentFile = false;
    _capturedNormalizedSamples.clear();
    _liveBars = List<double>.of(LiveStudioWaveform.idleHeights);
    _phase = StudioRecordPhase.idle;
  }

  Future<void> _startRecording() async {
    if (_phrases.isEmpty) return;

    final permitted = await _recorder.hasPermission();
    if (!mounted) return;
    if (!permitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Кыргызча үн базасын толуктоо үчүн микрофонго уруксат керек',
          ),
        ),
      );
      return;
    }

    try {
      final path = await _recorder.startWav16kMonoRecording(
        prefix: widget.category.apiValue.toLowerCase(),
      );
      if (!mounted) return;

      _capturedNormalizedSamples.clear();
      _liveBars = List<double>.filled(LiveStudioWaveform.barCount, 10.0);
      _activeWavPath = path;
      _submittedCurrentFile = false;

      unawaited(_amplitudeSub?.cancel());
      _amplitudeSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 70))
          .listen(_onAmplitudeSample);

      _stopwatch
        ..reset()
        ..start();
      _startUiClock();

      setState(() {
        _phase = StudioRecordPhase.recording;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Жаздырууну баштоо мүмкүн болгон жок: $error')),
      );
    }
  }

  void _onAmplitudeSample(Amplitude amplitude) {
    if (!mounted || _phase != StudioRecordPhase.recording) return;

    final barHeight = WaveformUtils.dbToBarHeight(
      amplitude.current,
      minHeight: 8.0,
      maxHeight: 56.0,
    );
    final normalized = ((barHeight - 8.0) / 48.0).clamp(0.08, 1.0);
    _capturedNormalizedSamples.add(normalized);

    setState(() {
      _liveBars = [..._liveBars.skip(1), barHeight];
    });
  }

  Future<void> _togglePauseResume() async {
    if (_phase == StudioRecordPhase.recording) {
      await _recorder.pause();
      _stopwatch.stop();
      if (!mounted) return;
      setState(() => _phase = StudioRecordPhase.paused);
    } else if (_phase == StudioRecordPhase.paused) {
      await _recorder.resume();
      _stopwatch.start();
      if (!mounted) return;
      setState(() => _phase = StudioRecordPhase.recording);
    }
  }

  Future<void> _onCentralMicPressed() async {
    if (_isLoadingPrompts || _phrases.isEmpty) return;
    switch (_phase) {
      case StudioRecordPhase.idle:
        await _startRecording();
      case StudioRecordPhase.paused:
        await _togglePauseResume();
      case StudioRecordPhase.recording:
        await _stopAndOpenReview();
    }
  }

  Future<void> _stopAndOpenReview() async {
    if (_phase == StudioRecordPhase.idle || _phrases.isEmpty) return;

    _stopwatch.stop();
    _uiTimer?.cancel();
    unawaited(_amplitudeSub?.cancel());
    _amplitudeSub = null;

    final recordedDuration = _elapsedSeconds < 0.3 ? 0.5 : _elapsedSeconds;
    final stoppedPath = await _recorder.stop();
    final wavPath = stoppedPath ?? _activeWavPath;
    if (!mounted || wavPath == null) return;

    setState(() {
      _activeWavPath = wavPath;
      _phase = StudioRecordPhase.idle;
    });

    final previewBars = WaveformUtils.resampleBars(
      _capturedNormalizedSamples,
      18,
      minHeight: 12.0,
      maxHeight: 46.0,
    );
    final compactBars = WaveformUtils.resampleBars(
      _capturedNormalizedSamples,
      10,
      minHeight: 8.0,
      maxHeight: 22.0,
    );
    final phrase = _phrases[_currentIndex];

    final reviewOutcome = await Navigator.of(context).push<AudioReviewOutcome>(
      MaterialPageRoute(
        builder: (_) => AudioReviewScreen(
          phrase: phrase,
          currentStep: _currentIndex + 1,
          totalSteps: _phrases.length,
          durationSeconds: recordedDuration,
          wavFilePath: wavPath,
          repository: widget.repository,
          speakerMetadata: widget.speakerMetadata,
          waveformBars: previewBars,
          compactWaveformBars: compactBars,
        ),
      ),
    );

    if (!mounted) return;

    if (reviewOutcome != null &&
        reviewOutcome.action == AudioReviewAction.submitted &&
        reviewOutcome.uploadedSubmission != null) {
      _submittedCurrentFile = true;
      final uploaded = reviewOutcome.uploadedSubmission!;
      widget.onSubmissionUploaded(uploaded);

      final hasNext = _currentIndex < _phrases.length - 1;
      final nextAction = await Navigator.of(context)
          .push<SubmissionSuccessAction>(
            MaterialPageRoute(
              builder: (_) => SubmissionSuccessScreen(
                submission: uploaded,
                hasNextPhrase: hasNext,
              ),
            ),
          );

      if (!mounted) return;

      switch (nextAction) {
        case SubmissionSuccessAction.nextPhrase:
          setState(() {
            if (hasNext) {
              _currentIndex++;
            }
            _resetStudioState();
          });
        case SubmissionSuccessAction.openMyRecordings:
          Navigator.of(context).pop();
          widget.onNavigateToMyRecordings?.call();
        case SubmissionSuccessAction.backToDashboard:
        case null:
          Navigator.of(context).pop();
          widget.onNavigateToDashboard?.call();
      }
    } else {
      await _recorder.deleteRecordingFile(wavPath);
      if (!mounted) return;
      setState(_resetStudioState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = _phrases.length;
    final stepNumber = totalSteps == 0 ? 0 : _currentIndex + 1;
    final progress = totalSteps == 0 ? 0.0 : stepNumber / totalSteps;
    final isSessionActive = _phase != StudioRecordPhase.idle;

    final (
      statusBg,
      statusDot,
      statusTextColor,
      statusLabel,
    ) = switch (_phase) {
      StudioRecordPhase.idle => (
        AppColors.surfaceContainer,
        AppColors.primary,
        AppColors.onSurfaceVariant,
        'Жаздырууга даяр · WAV 16 кГц',
      ),
      StudioRecordPhase.recording => (
        AppColors.primaryContainer,
        AppColors.mbankVibrant,
        AppColors.onPrimaryContainer,
        'Үн жазылууда...',
      ),
      StudioRecordPhase.paused => (
        AppColors.secondaryContainer,
        AppColors.mbankGold,
        AppColors.onSecondaryContainer,
        'Тынымда',
      ),
    };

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
                  // Top Studio Header
                  Column(
                    children: [
                      Row(
                        children: [
                          _CircularOutlineIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Артка кайтуу',
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            totalSteps == 0
                                ? '— / —'
                                : '$stepNumber / $totalSteps',
                            style: AppTypography.monoSm,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Container(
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
                                  widget.category.studioBadgeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                        child: LinearProgressIndicator(
                          value: _isLoadingPrompts ? null : progress,
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceContainer,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Center High-Contrast Reading Card (with loading & error states)
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.gutterLg,
                      ),
                      child: _buildPromptCardContent(),
                    ),
                  ),

                  // Bottom Studio Area
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppSpacing.radius2xl),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D111827),
                          blurRadius: 16,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: statusDot,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  statusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd.copyWith(
                                    color: statusTextColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _isInterview
                              ? _formatInterviewTimer(_stopwatch.elapsed)
                              : _formatTenths(_stopwatch.elapsed),
                          key: const Key('recording_timer_text'),
                          style: AppTypography.monoLg,
                        ),
                        if (_isInterview) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Шашпай, табигый маек кура бериңиз (3 мүнөткө чейин)',
                            textAlign: TextAlign.center,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.gutterLg),

                        LiveStudioWaveform(
                          barHeights: _liveBars,
                          isActive: _phase == StudioRecordPhase.recording,
                        ),

                        const SizedBox(height: AppSpacing.gutterLg),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Semantics(
                              button: true,
                              enabled: isSessionActive,
                              label: _phase == StudioRecordPhase.paused
                                  ? 'Улантуу'
                                  : 'Тыным',
                              child: Opacity(
                                opacity: isSessionActive ? 1.0 : 0.45,
                                child: InkWell(
                                  key: const Key('pause_resume_button'),
                                  onTap: isSessionActive
                                      ? _togglePauseResume
                                      : null,
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: const BoxDecoration(
                                      color: AppColors.surfaceContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      _phase == StudioRecordPhase.paused
                                          ? Icons.play_arrow_rounded
                                          : Icons.pause_rounded,
                                      size: 24,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterXl),

                            Semantics(
                              button: true,
                              label: switch (_phase) {
                                StudioRecordPhase.idle => 'Жаздырууну баштоо',
                                StudioRecordPhase.paused =>
                                  'Жаздырууну улантуу',
                                StudioRecordPhase.recording =>
                                  'Жаздырууну аяктоо',
                              },
                              child: Opacity(
                                opacity: (_isLoadingPrompts || _phrases.isEmpty)
                                    ? 0.45
                                    : 1.0,
                                child: GestureDetector(
                                  key: const Key('central_mic_button'),
                                  onTap: (_isLoadingPrompts || _phrases.isEmpty)
                                      ? null
                                      : _onCentralMicPressed,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: EdgeInsets.all(
                                      _phase == StudioRecordPhase.recording
                                          ? 6
                                          : 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _phase == StudioRecordPhase.paused
                                          ? AppColors.secondaryContainer
                                          : AppColors.primaryContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: const BoxDecoration(
                                        gradient: AppColors.emblemGradient,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0x4D009C4D),
                                            blurRadius: 24,
                                            offset: Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.mic_rounded,
                                        size: 34,
                                        color: AppColors.onPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterXl),

                            Semantics(
                              button: true,
                              enabled: isSessionActive,
                              label: 'Токтотуу',
                              child: Opacity(
                                opacity: isSessionActive ? 1.0 : 0.45,
                                child: InkWell(
                                  key: const Key('stop_recording_button'),
                                  onTap: isSessionActive
                                      ? _stopAndOpenReview
                                      : null,
                                  customBorder: const CircleBorder(),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: const BoxDecoration(
                                      color: AppColors.errorContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.stop_rounded,
                                      size: 24,
                                      color: AppColors.onErrorContainer,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPromptCardContent() {
    if (_isLoadingPrompts) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Column(
          children: [
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Тапшырмалар жүктөлүүдө...',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    if (_loadErrorMessage != null || _phrases.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 32,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              _loadErrorMessage ?? 'Сүйлөмдөр табылган жок',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _loadPrompts(forceRefresh: true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Кайра жүктөө'),
            ),
          ],
        ),
      );
    }

    final phrase = _phrases[_currentIndex];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F111827),
            blurRadius: 24,
            offset: Offset(0, 6),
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
                      ? 'Маек үчүн суроо (эркин баарлашуу)'
                      : 'Төмөнкү сүйлөмдү окуп бериңиз',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      duration: Duration(seconds: 2),
                      content: Text(
                        'Үлгү айтылышы: табигый интонация менен так окуңуз.',
                      ),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.volume_up_rounded,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Text(
            phrase.quotedText,
            style: widget.category == VoiceTaskCategory.stt
                ? AppTypography.headlineLg
                : AppTypography.titleLg.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.gutterLg),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.gutterSm),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.surfaceContainer),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    (phrase.hint != null && phrase.hint!.trim().isNotEmpty)
                        ? phrase.hint!
                        : 'Табигый ылдамдыкта сүйлөңүз',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '+${phrase.points} упай',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CircularOutlineIconButton extends StatelessWidget {
  const _CircularOutlineIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.outlineVariant),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A111827),
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: AppColors.onSurface),
        ),
      ),
    );
  }
}
