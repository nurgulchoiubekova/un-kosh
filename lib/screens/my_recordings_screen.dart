import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../services/voice_audio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../widgets/recording_history_card.dart';

enum _RecordingFilter { all, pending, approved, rerecord }

/// My Recordings Screen ("ҮН КОШ — Менин жаздырууларым") matching stitch_design/_7/code.html,
/// fetching recordings via [VoiceRepository] / `ApiService.fetchMyRecordings` with loading & error states.
class MyRecordingsScreen extends StatefulWidget {
  const MyRecordingsScreen({
    super.key,
    required this.repository,
    required this.totalSubmittedCount,
    required this.approvedTotalCount,
    required this.pendingTotalCount,
    required this.onRerecordSubmission,
    this.contributorName,
    this.playerService,
  });

  final VoiceRepository repository;
  final int totalSubmittedCount;
  final int approvedTotalCount;
  final int pendingTotalCount;
  final ValueChanged<RecordedSubmission> onRerecordSubmission;
  final String? contributorName;
  final VoiceAudioPlayerService? playerService;

  @override
  State<MyRecordingsScreen> createState() => _MyRecordingsScreenState();
}

class _MyRecordingsScreenState extends State<MyRecordingsScreen> {
  _RecordingFilter _activeFilter = _RecordingFilter.all;
  late final VoiceAudioPlayerService _player =
      widget.playerService ?? VoiceAudioDependencies.playerFactory();

  List<RecordedSubmission> _submissions = const <RecordedSubmission>[];
  bool _isLoading = true;
  String? _errorMessage;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<VoicePlaybackState>? _stateSub;

  String? _playingId;
  String? _loadedAudioSource;
  Duration _activeTotalDuration = const Duration(seconds: 4);
  double _playProgress = 0.0;
  Timer? _mockTimer;

  @override
  void initState() {
    super.initState();
    _initPlayerStreams();
    _loadRecordings();
  }

  void _initPlayerStreams() {
    _positionSub = _player.positionStream.listen((pos) {
      if (!mounted || _playingId == null || _loadedAudioSource == null) return;
      final totalMs = _activeTotalDuration.inMilliseconds;
      if (totalMs <= 0) return;
      setState(() {
        _playProgress = (pos.inMilliseconds / totalMs).clamp(0.0, 1.0);
      });
    });

    _durationSub = _player.durationStream.listen((dur) {
      if (!mounted || dur == null || dur.inMilliseconds <= 0) return;
      _activeTotalDuration = dur;
    });

    _stateSub = _player.playbackStateStream.listen((state) async {
      if (!mounted || _loadedAudioSource == null) return;
      if (state.isCompleted) {
        await _player.pause();
        await _player.seek(Duration.zero);
        if (!mounted) return;
        setState(() {
          _playingId = null;
          _playProgress = 0.0;
        });
      }
    });
  }

  Future<void> _loadRecordings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await widget.repository.getMyRecordings(
        userName: widget.contributorName,
      );
      if (!mounted) return;
      setState(() {
        _submissions = fetched;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.messageKy;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.messageKy)));
    } catch (error) {
      if (!mounted) return;
      const msg = 'Жаздырууларды жүктөө мүмкүн болгон жок.';
      setState(() {
        _isLoading = false;
        _errorMessage = msg;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$msg ($error)')));
    }
  }

  @override
  void dispose() {
    _mockTimer?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _togglePlay(RecordedSubmission item) async {
    _mockTimer?.cancel();

    if (_playingId == item.id) {
      if (item.isPlayable) {
        await _player.pause();
      }
      if (!mounted) return;
      setState(() => _playingId = null);
      return;
    }

    if (_loadedAudioSource != null) {
      await _player.stop();
    }

    if (item.hasLocalAudio || item.hasRemoteAudio) {
      try {
        _activeTotalDuration = Duration(
          milliseconds: (item.durationSeconds * 1000).round().clamp(
            200,
            3600000,
          ),
        );
        final Duration? dur;
        if (item.hasLocalAudio) {
          dur = await _player.setFilePath(item.localAudioPath!);
          _loadedAudioSource = item.localAudioPath;
        } else {
          dur = await _player.setAudioUrl(item.audioUrl!);
          _loadedAudioSource = item.audioUrl;
        }
        if (dur != null && dur.inMilliseconds > 0) {
          _activeTotalDuration = dur;
        }
        if (!mounted) return;
        setState(() {
          _playingId = item.id;
          _playProgress = 0.0;
        });
        await _player.play();
        return;
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Аудиону ойнотуу мүмкүн эмес: $error')),
        );
        return;
      }
    }

    _loadedAudioSource = null;
    setState(() {
      _playingId = item.id;
      _playProgress = 0.1;
    });

    _mockTimer = Timer.periodic(const Duration(milliseconds: 120), (timer) {
      if (!mounted) return;
      setState(() {
        _playProgress += 0.12;
        if (_playProgress >= 1.0) {
          _playProgress = 1.0;
          _playingId = null;
          timer.cancel();
        }
      });
    });
  }

  List<RecordedSubmission> get _filteredSubmissions {
    return switch (_activeFilter) {
      _RecordingFilter.all => _submissions,
      _RecordingFilter.pending =>
        _submissions
            .where((s) => s.status == RecordingVerificationStatus.pendingReview)
            .toList(),
      _RecordingFilter.approved =>
        _submissions
            .where((s) => s.status == RecordingVerificationStatus.approved)
            .toList(),
      _RecordingFilter.rerecord =>
        _submissions
            .where((s) => s.status == RecordingVerificationStatus.needsRerecord)
            .toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final hasLoadedLive = !_isLoading && _errorMessage == null;
    final allCount = hasLoadedLive
        ? _submissions.length
        : widget.totalSubmittedCount;
    final pendingCount = hasLoadedLive
        ? _submissions
              .where(
                (s) => s.status == RecordingVerificationStatus.pendingReview,
              )
              .length
        : widget.pendingTotalCount;
    final approvedCount = hasLoadedLive
        ? _submissions
              .where((s) => s.status == RecordingVerificationStatus.approved)
              .length
        : widget.approvedTotalCount;
    final rerecordCount = _submissions
        .where((s) => s.status == RecordingVerificationStatus.needsRerecord)
        .length;
    final items = _filteredSubmissions;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.gutterLg,
                    AppSpacing.pageMargin,
                    AppSpacing.gutterSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.of(context).pop(),
                            customBorder: const CircleBorder(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLowest,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.outlineVariant,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Менин жаздырууларым',
                              style: AppTypography.headlineMd,
                            ),
                          ),
                          IconButton(
                            onPressed: _isLoading ? null : _loadRecordings,
                            tooltip: 'Жаңылоо',
                            icon: const Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FilterPill(
                            label: 'Баары ($allCount)',
                            isSelected: _activeFilter == _RecordingFilter.all,
                            onTap: () => setState(
                              () => _activeFilter = _RecordingFilter.all,
                            ),
                          ),
                          _FilterPill(
                            label: 'Текшерилүүдө ($pendingCount)',
                            isSelected:
                                _activeFilter == _RecordingFilter.pending,
                            onTap: () => setState(
                              () => _activeFilter = _RecordingFilter.pending,
                            ),
                          ),
                          _FilterPill(
                            label: 'Кабыл алынды ($approvedCount)',
                            isSelected:
                                _activeFilter == _RecordingFilter.approved,
                            onTap: () => setState(
                              () => _activeFilter = _RecordingFilter.approved,
                            ),
                          ),
                          _FilterPill(
                            label: 'Кайра жаздыруу ($rerecordCount)',
                            isSelected:
                                _activeFilter == _RecordingFilter.rerecord,
                            onTap: () => setState(
                              () => _activeFilter = _RecordingFilter.rerecord,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(child: _buildBody(items)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<RecordedSubmission> items) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadRecordings,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Кайра аракет кылуу'),
              ),
            ],
          ),
        ),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Text(
          'Бул категорияда жаздыруулар жок',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadRecordings,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.gutterSm,
          AppSpacing.pageMargin,
          24,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterMd),
        itemBuilder: (context, index) {
          final submission = items[index];
          return RecordingHistoryCard(
            submission: submission,
            isPlaying: _playingId == submission.id,
            playbackProgress: _playProgress,
            onTogglePlay: () => _togglePlay(submission),
            onRerecord: () {
              Navigator.of(context).pop();
              widget.onRerecordSubmission(submission);
            },
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          border: isSelected
              ? null
              : Border.all(color: AppColors.outlineVariant),
        ),
        child: Text(
          label,
          style: AppTypography.labelMd.copyWith(
            color: isSelected
                ? AppColors.onPrimary
                : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
