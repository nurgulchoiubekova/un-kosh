import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/un_kosh_bottom_nav.dart';
import 'contributor_onboarding_screen.dart';
import 'home_screen.dart';
import 'leaderboard_screen.dart';
import 'my_recordings_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'tasks_screen.dart';
import 'voice_recording_screen.dart';
import 'welcome_screen.dart';

/// Main 5-Tab MBANK Shell connecting:
/// 0: Башкы бет, 1: Тапшырмалар, 2: Рейтинг, 3: Сыйлыктар, 4: Профиль
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.repository,
    this.contributorProfile,
    this.onContributorChanged,
    this.initialTabIndex = 0,
  });

  final VoiceRepository repository;
  final ContributorProfileConfig? contributorProfile;
  final ValueChanged<ContributorProfileConfig>? onContributorChanged;
  final int initialTabIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialTabIndex;
  VoiceTaskCategory _activeTaskCategory = VoiceTaskCategory.stt;

  // Contributor identity (synced with onboarding & ProfileScreen)
  late String _homeDisplayName =
      widget.contributorProfile?.displayName ??
      (widget.repository.isMockMode ? 'Нургул Асанова' : 'Нургуль Чоюбекова');
  late String _profileFullName =
      widget.contributorProfile?.fullName ?? 'Нургуль Чоюбекова';
  late String _department =
      widget.contributorProfile?.department ?? 'Маалыматтарды анализдөө бөлүмү';
  late String _selectedDialect =
      widget.contributorProfile?.dialectLabel ?? 'Борбордук (Бишкек, Чүй)';
  late String _regionCode = widget.contributorProfile?.regionCode ?? 'Бишкек';
  bool _notificationsEnabled = true;

  // Gamification & moderation stats (live from FastAPI when !isMockMode)
  late int _approvedPoints = widget.repository.isMockMode ? 1420 : 0;
  late int _pendingPoints = widget.repository.isMockMode ? 45 : 0;
  int _redeemedPointsInSession = 0;
  late int _completedToday = widget.repository.isMockMode ? 12 : 0;
  final int _dailyTarget = 20;
  late int _totalSubmittedCount = widget.repository.isMockMode ? 48 : 0;
  late int _approvedCount = widget.repository.isMockMode ? 40 : 0;
  late int _pendingCount = widget.repository.isMockMode ? 6 : 0;
  late int _userRank = widget.repository.isMockMode ? 5 : 0;
  late int _totalLeaderboardRecordings = widget.repository.isMockMode ? 142 : 0;
  late int _needsRerecordCount = widget.repository.isMockMode ? 2 : 0;
  int _syncRevision = 0;

  List<LeaderboardEntry> _homeTopThree = const <LeaderboardEntry>[];
  bool _isHomeLeaderboardLoading = true;
  String? _serverWarningMessage;

  late final Set<String> _recordedPhraseIds = widget.repository.isMockMode
      ? {'1', '2', '5', '11'}
      : <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_syncWithBackend());
  }

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextProfile = widget.contributorProfile;
    if (nextProfile != null && nextProfile != oldWidget.contributorProfile) {
      _applyContributorProfile(nextProfile, triggerSync: true);
    }
  }

  void _applyContributorProfile(
    ContributorProfileConfig profile, {
    required bool triggerSync,
  }) {
    setState(() {
      _profileFullName = profile.fullName;
      _homeDisplayName = profile.displayName;
      _department = profile.department;
      _selectedDialect = profile.dialectLabel;
      _regionCode = profile.regionCode;
    });
    if (triggerSync) {
      unawaited(_syncWithBackend());
    }
  }

  void _resetStateForModeSwitch({required bool useMockMode}) {
    _redeemedPointsInSession = 0;
    if (useMockMode) {
      _approvedPoints = 1420;
      _pendingPoints = 45;
      _completedToday = 12;
      _totalSubmittedCount = 48;
      _approvedCount = 40;
      _pendingCount = 6;
      _userRank = 5;
      _totalLeaderboardRecordings = 142;
      _needsRerecordCount = 2;
      _recordedPhraseIds
        ..clear()
        ..addAll(const {'1', '2', '5', '11'});
    } else {
      _approvedPoints = 0;
      _pendingPoints = 0;
      _completedToday = 0;
      _totalSubmittedCount = 0;
      _approvedCount = 0;
      _pendingCount = 0;
      _userRank = 0;
      _totalLeaderboardRecordings = 0;
      _needsRerecordCount = 0;
      _recordedPhraseIds.clear();
    }
  }

  Future<void> _syncWithBackend() async {
    setState(() => _serverWarningMessage = null);

    List<LeaderboardEntry> weekly = const <LeaderboardEntry>[];
    try {
      weekly = await widget.repository.getLeaderboard('weekly');
      if (!mounted) return;
      final normalizedUser = _profileFullName.trim().toLowerCase();
      LeaderboardEntry? myEntry;
      for (final entry in weekly) {
        if (entry.userName.trim().toLowerCase() == normalizedUser) {
          myEntry = entry;
          break;
        }
      }

      setState(() {
        _homeTopThree = weekly.take(3).toList();
        _isHomeLeaderboardLoading = false;
        _serverWarningMessage = null;
        if (!widget.repository.isMockMode) {
          _userRank = myEntry?.rank ?? 0;
          if (myEntry != null) {
            _totalLeaderboardRecordings = myEntry.recordingsCount;
          }
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isHomeLeaderboardLoading = false;
        _serverWarningMessage = error.messageKy;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isHomeLeaderboardLoading = false);
    }

    try {
      final myRecs = await widget.repository.getMyRecordings(
        userName: widget.repository.isMockMode ? null : _profileFullName,
      );
      if (!mounted) return;

      setState(() {
        _needsRerecordCount = myRecs
            .where((s) => s.status == RecordingVerificationStatus.needsRerecord)
            .length;

        if (!widget.repository.isMockMode) {
          final approvedRecs = myRecs
              .where((s) => s.status == RecordingVerificationStatus.approved)
              .toList();
          final pendingRecs = myRecs
              .where(
                (s) => s.status == RecordingVerificationStatus.pendingReview,
              )
              .toList();
          final now = DateTime.now();
          final todayValidCount = myRecs.where((s) {
            if (s.status == RecordingVerificationStatus.needsRerecord) {
              return false;
            }
            final created = s.createdAt;
            if (created == null) return true;
            return created.year == now.year &&
                created.month == now.month &&
                created.day == now.day;
          }).length;

          final rawApprovedPts = approvedRecs.fold<int>(
            0,
            (sum, item) => sum + item.points,
          );
          final rawPendingPts = pendingRecs.fold<int>(
            0,
            (sum, item) => sum + item.points,
          );

          _totalSubmittedCount = myRecs.length;
          _approvedCount = approvedRecs.length;
          _pendingCount = pendingRecs.length;
          _approvedPoints = (rawApprovedPts - _redeemedPointsInSession).clamp(
            0,
            1 << 30,
          );
          _pendingPoints = rawPendingPts;
          _completedToday = todayValidCount;
          if (_userRank == 0) {
            _totalLeaderboardRecordings = myRecs.length;
          }

          _recordedPhraseIds.clear();
          for (final rec in myRecs) {
            if (rec.promptId.isNotEmpty &&
                rec.status != RecordingVerificationStatus.needsRerecord) {
              _recordedPhraseIds.add(rec.promptId);
            }
          }
        }
        _syncRevision++;
      });
    } catch (_) {
      // Keep current counts if local FastAPI server is temporarily unreachable.
    }
  }

  String get _userInitials {
    final parts = _profileFullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'НЧ';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts[0].characters.first}${parts[1].characters.first}'
        .toUpperCase();
  }

  Map<String, String> get _speakerMetadata => <String, String>{
    'user_name': _profileFullName,
    'department': _department,
    'region': _regionCode,
    'gender': 'female',
    'ageGroup': '25-34',
  };

  Future<void> _openVoiceStudio(
    VoiceTaskCategory category, {
    int initialIndex = 3,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => VoiceRecordingScreen(
          category: category,
          repository: widget.repository,
          speakerMetadata: _speakerMetadata,
          initialIndex: initialIndex,
          onSubmissionUploaded: _handleUploadedSubmission,
          onNavigateToDashboard: () {
            if (!mounted) return;
            setState(() => _currentIndex = 0);
            unawaited(_syncWithBackend());
          },
          onNavigateToMyRecordings: () {
            if (!mounted) return;
            setState(() => _currentIndex = 4);
            _openMyRecordings();
          },
        ),
      ),
    );
    if (mounted) {
      unawaited(_syncWithBackend());
    }
  }

  void _handleUploadedSubmission(RecordedSubmission submission) {
    setState(() {
      _recordedPhraseIds.add(submission.phraseId);
      // AGENTS.md rule: increment pending points only (+10 STT, +20 TTS)
      _pendingPoints += submission.points;
      if (_completedToday < _dailyTarget) {
        _completedToday++;
      }
      _totalSubmittedCount++;
      _pendingCount++;
      _totalLeaderboardRecordings++;
    });
  }

  void _handleRedeemReward(RewardItemModel reward) {
    final cost = reward.pointsCost ?? 0;
    if (_approvedPoints < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Алмаштыруу үчүн упай жетишсиз. Дагы үн жаздырыңыз!'),
        ),
      );
      return;
    }

    setState(() {
      _redeemedPointsInSession += cost;
      _approvedPoints -= cost;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${reward.title} ийгиликтүү кошулду! (-$cost упай)'),
      ),
    );
  }

  Future<void> _openMyRecordings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MyRecordingsScreen(
          repository: widget.repository,
          contributorName: widget.repository.isMockMode
              ? null
              : _profileFullName,
          totalSubmittedCount: _totalSubmittedCount,
          approvedTotalCount: _approvedCount,
          pendingTotalCount: _pendingCount,
          onRerecordSubmission: (submission) async {
            int targetIndex = 0;
            try {
              final phrases = await widget.repository.getPrompts(
                submission.category,
              );
              final idx = phrases.indexWhere(
                (p) => p.id == submission.phraseId,
              );
              if (idx >= 0) targetIndex = idx;
            } catch (_) {
              targetIndex = 0;
            }
            if (!mounted) return;
            unawaited(
              _openVoiceStudio(submission.category, initialIndex: targetIndex),
            );
          },
        ),
      ),
    );
    if (mounted) {
      unawaited(_syncWithBackend());
    }
  }

  void _openContributorEditor() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => ContributorOnboardingScreen(
          showCloseButton: true,
          initialProfile: ContributorProfileConfig(
            fullName: _profileFullName,
            department: _department,
            dialectLabel: _selectedDialect,
            regionCode: _regionCode,
            consentAccepted: true,
          ),
          onComplete: (updated) {
            Navigator.of(routeContext).pop();
            _applyContributorProfile(updated, triggerSync: true);
            widget.onContributorChanged?.call(updated);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Профиль жаңыртылды: ${updated.fullName} (${updated.department})',
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openAboutWelcome() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (routeContext) => WelcomeScreen(
          showCloseButton: true,
          onStart: () => Navigator.of(routeContext).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMock = widget.repository.isMockMode;

    final pages = <Widget>[
      HomeScreen(
        userDisplayName: _homeDisplayName,
        userInitials: _userInitials,
        approvedPoints: _approvedPoints,
        pendingPoints: _pendingPoints,
        completedToday: _completedToday,
        dailyTarget: _dailyTarget,
        topThreeLeaderboard: _homeTopThree,
        isLeaderboardLoading: _isHomeLeaderboardLoading,
        serverWarningMessage: _serverWarningMessage,
        onRetryServer: _syncWithBackend,
        onRefresh: _syncWithBackend,
        onSelectCategory: (category) {
          setState(() => _activeTaskCategory = category);
          unawaited(
            _openVoiceStudio(
              category,
              initialIndex: category == VoiceTaskCategory.stt ? 3 : 0,
            ),
          );
        },
        onOpenAllTasks: () => setState(() => _currentIndex = 1),
        onOpenInterviewTasks: () => setState(() {
          _activeTaskCategory = VoiceTaskCategory.interview;
          _currentIndex = 1;
        }),
        onOpenLeaderboard: () => setState(() => _currentIndex = 2),
        onOpenRewards: () => setState(() => _currentIndex = 3),
      ),
      TasksScreen(
        initialCategory: _activeTaskCategory,
        repository: widget.repository,
        isMockMode: isMock,
        baseUrl: widget.repository.apiService.baseUrl,
        recordedPhraseIds: _recordedPhraseIds,
        onCategoryChanged: (category) {
          setState(() => _activeTaskCategory = category);
        },
        onStartStudio: (category, index) {
          setState(() => _activeTaskCategory = category);
          unawaited(_openVoiceStudio(category, initialIndex: index));
        },
      ),
      LeaderboardScreen(
        repository: widget.repository,
        syncRevision: _syncRevision,
        userRank: _userRank,
        userRecordingsCount: _totalLeaderboardRecordings,
        userPoints: _approvedPoints,
        userInitials: _userInitials,
        onRefreshStats: _syncWithBackend,
      ),
      RewardsScreen(
        totalPoints: _approvedPoints,
        pendingPoints: isMock ? (_pendingPoints + 135) : _pendingPoints,
        streakDays: isMock ? 7 : (_totalSubmittedCount > 0 ? 1 : 0),
        onRedeemReward: _handleRedeemReward,
      ),
      ProfileScreen(
        fullName: _profileFullName,
        departmentBadge: 'MBANK Кызматкери • $_department',
        initials: _userInitials,
        submittedCount: _totalSubmittedCount,
        approvedCount: _approvedCount,
        totalPoints: _approvedPoints,
        needsRerecordCount: _needsRerecordCount,
        selectedDialect: _selectedDialect,
        notificationsEnabled: _notificationsEnabled,
        isMockMode: isMock,
        currentBaseUrl: widget.repository.apiService.baseUrl,
        onOpenMyRecordings: _openMyRecordings,
        onRefresh: _syncWithBackend,
        onChangeDialect: (dialect) {
          final region = dialect.contains('Түндүк')
              ? 'Түндүк'
              : (dialect.contains('Түштүк') ? 'Түштүк' : 'Бишкек');
          final updated = ContributorProfileConfig(
            fullName: _profileFullName,
            department: _department,
            dialectLabel: dialect,
            regionCode: region,
            consentAccepted: true,
          );
          _applyContributorProfile(updated, triggerSync: false);
          widget.onContributorChanged?.call(updated);
        },
        onToggleNotifications: (enabled) =>
            setState(() => _notificationsEnabled = enabled),
        onEditProfile: (newName) {
          final updated = ContributorProfileConfig(
            fullName: newName,
            department: _department,
            dialectLabel: _selectedDialect,
            regionCode: _regionCode,
            consentAccepted: true,
          );
          _applyContributorProfile(updated, triggerSync: true);
          widget.onContributorChanged?.call(updated);
        },
        onSwitchContributor: _openContributorEditor,
        onConfigureBackend: ({required useMockMode, required baseUrl}) {
          setState(() {
            widget.repository.configureBackend(
              useMockMode: useMockMode,
              baseUrl: baseUrl,
            );
            _resetStateForModeSwitch(useMockMode: useMockMode);
          });
          unawaited(_syncWithBackend());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                useMockMode
                    ? 'Демо / Оффлайн режим иштетилди'
                    : 'API сервер туташтырылды: $baseUrl',
              ),
            ),
          );
        },
        onOpenAboutPlatform: _openAboutWelcome,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SizedBox.expand(
              child: IndexedStack(
                index: _currentIndex,
                sizing: StackFit.expand,
                children: pages,
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: UnKoshBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
              unawaited(_syncWithBackend());
            },
          ),
        ),
      ),
    );
  }
}
