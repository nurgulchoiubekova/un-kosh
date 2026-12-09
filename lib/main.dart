import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

import 'models/voice_models.dart';
import 'repositories/voice_repository.dart';
import 'screens/contributor_onboarding_screen.dart';
import 'screens/main_shell_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/contributor_storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const UnKoshApp());
}

enum _AppStage { welcome, onboarding, mainShell }

class UnKoshApp extends StatefulWidget {
  const UnKoshApp({
    super.key,
    this.showWelcomeInitially = true,
    this.requireOnboarding,
    this.initialContributor,
    this.storageService,
    this.repository,
  });

  final bool showWelcomeInitially;

  /// When null, onboarding is shown in live FastAPI mode (`!repository.isMockMode`)
  /// if no saved contributor profile exists yet.
  final bool? requireOnboarding;
  final ContributorProfileConfig? initialContributor;
  final ContributorStorageService? storageService;
  final VoiceRepository? repository;

  @override
  State<UnKoshApp> createState() => _UnKoshAppState();
}

class _UnKoshAppState extends State<UnKoshApp> {
  late final VoiceRepository _repository =
      widget.repository ?? VoiceRepository();
  late final ContributorStorageService _storage =
      widget.storageService ?? ContributorStorageService();

  late ContributorProfileConfig? _contributor = widget.initialContributor;
  late _AppStage _stage = widget.showWelcomeInitially
      ? _AppStage.welcome
      : ((widget.requireOnboarding ?? false) && _contributor == null
            ? _AppStage.onboarding
            : _AppStage.mainShell);

  @override
  void initState() {
    super.initState();
    if (_contributor == null) {
      unawaited(_restoreSavedContributor());
    }
  }

  Future<void> _restoreSavedContributor() async {
    final saved = await _storage.loadProfile();
    if (!mounted || saved == null) return;
    setState(() {
      _contributor = saved;
    });
  }

  void _handleWelcomeStart() {
    final shouldShowOnboarding =
        widget.requireOnboarding ??
        (!_repository.isMockMode && _contributor == null);
    setState(() {
      _stage = shouldShowOnboarding
          ? _AppStage.onboarding
          : _AppStage.mainShell;
    });
  }

  void _handleOnboardingComplete(ContributorProfileConfig profile) {
    unawaited(_storage.saveProfile(profile));
    setState(() {
      _contributor = profile;
      _stage = _AppStage.mainShell;
    });
  }

  void _handleContributorUpdated(ContributorProfileConfig profile) {
    unawaited(_storage.saveProfile(profile));
    setState(() {
      _contributor = profile;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ҮН КОШ — MBANK Кыргызча үн AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
          PointerDeviceKind.unknown,
        },
      ),
      home: switch (_stage) {
        _AppStage.welcome => WelcomeScreen(onStart: _handleWelcomeStart),
        _AppStage.onboarding => ContributorOnboardingScreen(
          initialProfile: _contributor,
          onComplete: _handleOnboardingComplete,
        ),
        _AppStage.mainShell => MainShellScreen(
          repository: _repository,
          contributorProfile: _contributor,
          onContributorChanged: _handleContributorUpdated,
        ),
      },
    );
  }
}
