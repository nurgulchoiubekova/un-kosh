import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';
import '../repositories/voice_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/un_kosh_bottom_nav.dart';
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
    this.initialTabIndex = 0,
  });

  final VoiceRepository repository;
  final int initialTabIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialTabIndex;
  VoiceTaskCategory _activeTaskCategory = VoiceTaskCategory.stt;

  // User profile & gamification state
  String _homeDisplayName = 'Нургул Асанова';
  String _profileFullName = 'Нургуль Чоюбекова';
  String _selectedDialect = 'Борбордук (Түндүк / Түштүк / Борбордук)';
  bool _notificationsEnabled = true;

  int _approvedPoints = 1420;
  int _pendingPoints = 45;
  int _completedToday = 12;
  final int _dailyTarget = 20;
  int _totalSubmittedCount = 48;
  final int _approvedCount = 40;
  int _pendingCount = 6;
  int _totalLeaderboardRecordings = 142;
  int _needsRerecordCount = 2;

  List<LeaderboardEntry> _homeTopThree = const <LeaderboardEntry>[];
  bool _isHomeLeaderboardLoading = true;

  final Set<String> _recordedPhraseIds = {'stt_1', 'stt_2', 'stt_5', 'tts_1'};

  @override
  void initState() {
    super.initState();
    _bootstrapInitialData();
  }

  Future<void> _bootstrapInitialData() async {
    try {
      final weekly = await widget.repository.getLeaderboard('weekly');
      if (!mounted) return;
      setState(() {
        _homeTopThree = weekly.take(3).toList();
        _isHomeLeaderboardLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isHomeLeaderboardLoading = false);
    }

    try {
      final myRecs = await widget.repository.getMyRecordings();
      if (!mounted) return;
      setState(() {
        _needsRerecordCount = myRecs
            .where((s) => s.status == RecordingVerificationStatus.needsRerecord)
            .length;
      });
    } catch (_) {
      // Keep default badge count if offline API is unreachable.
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
    'gender': 'female',
    'ageGroup': '25-34',
    'region': _selectedDialect.split(' ').first,
  };

  void _openVoiceStudio(VoiceTaskCategory category, {int initialIndex = 3}) {
    Navigator.of(context).push<void>(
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
          },
          onNavigateToMyRecordings: () {
            if (!mounted) return;
            setState(() => _currentIndex = 4);
            _openMyRecordings();
          },
        ),
      ),
    );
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
      _approvedPoints -= cost;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${reward.title} ийгиликтүү кошулду! (-$cost упай)'),
      ),
    );
  }

  void _openMyRecordings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MyRecordingsScreen(
          repository: widget.repository,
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
            _openVoiceStudio(submission.category, initialIndex: targetIndex);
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
        onSelectCategory: (category) {
          setState(() => _activeTaskCategory = category);
          _openVoiceStudio(
            category,
            initialIndex: category == VoiceTaskCategory.stt ? 3 : 0,
          );
        },
        onOpenAllTasks: () => setState(() => _currentIndex = 1),
        onOpenLeaderboard: () => setState(() => _currentIndex = 2),
        onOpenRewards: () => setState(() => _currentIndex = 3),
      ),
      TasksScreen(
        initialCategory: _activeTaskCategory,
        repository: widget.repository,
        recordedPhraseIds: _recordedPhraseIds,
        onStartStudio: (category, index) {
          setState(() => _activeTaskCategory = category);
          _openVoiceStudio(category, initialIndex: index);
        },
      ),
      LeaderboardScreen(
        repository: widget.repository,
        userRank: 5,
        userRecordingsCount: _totalLeaderboardRecordings,
        userPoints: _approvedPoints,
        userInitials: _userInitials,
      ),
      RewardsScreen(
        totalPoints: _approvedPoints,
        pendingPoints: _pendingPoints + 135,
        streakDays: 7,
        onRedeemReward: _handleRedeemReward,
      ),
      ProfileScreen(
        fullName: _profileFullName,
        departmentBadge: 'MBANK Кызматкери • Маалыматтарды анализдөө бөлүмү',
        initials: _userInitials,
        submittedCount: _totalSubmittedCount,
        approvedCount: _approvedCount,
        totalPoints: _approvedPoints,
        needsRerecordCount: _needsRerecordCount,
        selectedDialect: _selectedDialect,
        notificationsEnabled: _notificationsEnabled,
        isMockMode: widget.repository.isMockMode,
        currentBaseUrl: widget.repository.apiService.baseUrl,
        onOpenMyRecordings: _openMyRecordings,
        onChangeDialect: (dialect) =>
            setState(() => _selectedDialect = dialect),
        onToggleNotifications: (enabled) =>
            setState(() => _notificationsEnabled = enabled),
        onEditProfile: (newName) {
          setState(() {
            _profileFullName = newName;
            _homeDisplayName = newName;
          });
        },
        onConfigureBackend: ({required useMockMode, required baseUrl}) {
          setState(() {
            widget.repository.configureBackend(
              useMockMode: useMockMode,
              baseUrl: baseUrl,
            );
          });
          unawaited(_bootstrapInitialData());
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: SafeArea(
            bottom: false,
            child: IndexedStack(index: _currentIndex, children: pages),
          ),
        ),
      ),
      bottomNavigationBar: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: UnKoshBottomNav(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ),
      ),
    );
  }
}
