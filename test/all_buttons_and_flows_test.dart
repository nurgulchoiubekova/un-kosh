import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:un_kosh/main.dart';
import 'package:un_kosh/repositories/voice_repository.dart';
import 'package:un_kosh/services/api_service.dart';
import 'package:un_kosh/services/voice_audio_service.dart';

class _ButtonTestRecorder implements VoiceAudioRecorderService {
  _ButtonTestRecorder(this.tempDir);

  final Directory tempDir;
  final StreamController<Amplitude> _ampCtrl =
      StreamController<Amplitude>.broadcast();
  int _count = 0;
  String? _lastPath;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String> startWav16kMonoRecording({String prefix = 'unkosh'}) async {
    _count++;
    final filePath = p.join(tempDir.path, '${prefix}_btn_$_count.wav');
    File(filePath).writeAsBytesSync(List<int>.filled(44, 0));
    _lastPath = filePath;
    return filePath;
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) => _ampCtrl.stream;

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<String?> stop() async => _lastPath;

  @override
  Future<void> deleteRecordingFile(String? filePath) async {
    if (filePath == null) return;
    final f = File(filePath);
    if (f.existsSync()) f.deleteSync();
  }

  @override
  Future<void> dispose() async {
    if (!_ampCtrl.isClosed) unawaited(_ampCtrl.close());
  }
}

class _ButtonTestPlayer implements VoiceAudioPlayerService {
  final StreamController<Duration> _pos =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> _dur =
      StreamController<Duration?>.broadcast();
  final StreamController<VoicePlaybackState> _state =
      StreamController<VoicePlaybackState>.broadcast();

  @override
  Stream<Duration> get positionStream => _pos.stream;

  @override
  Stream<Duration?> get durationStream => _dur.stream;

  @override
  Stream<VoicePlaybackState> get playbackStateStream => _state.stream;

  @override
  Future<Duration?> setFilePath(String filePath) async {
    const dur = Duration(seconds: 2);
    _dur.add(dur);
    return dur;
  }

  @override
  Future<Duration?> setAudioUrl(String url) async {
    const dur = Duration(seconds: 2);
    _dur.add(dur);
    return dur;
  }

  @override
  Future<void> play() async =>
      _state.add(const VoicePlaybackState(isPlaying: true, isCompleted: false));

  @override
  Future<void> pause() async => _state.add(
    const VoicePlaybackState(isPlaying: false, isCompleted: false),
  );

  @override
  Future<void> stop() async => _state.add(
    const VoicePlaybackState(isPlaying: false, isCompleted: false),
  );

  @override
  Future<void> seek(Duration position) async => _pos.add(position);

  @override
  Future<void> dispose() async {
    unawaited(_pos.close());
    unawaited(_dur.close());
    unawaited(_state.close());
  }
}

VoiceRepository _mockRepo() => VoiceRepository(
  apiService: ApiService(
    client: ApiClient(useMockMode: true, mockLatency: Duration.zero),
  ),
);

void main() {
  tearDown(VoiceAudioDependencies.resetToReal);

  testWidgets('All Home, Rewards, Leaderboard, and Profile buttons work', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      UnKoshApp(showWelcomeInitially: false, repository: _mockRepo()),
    );
    await tester.pumpAndSettle();

    // 1. Home -> PointsPill opens Rewards tab
    await tester.tap(find.text('1 420 упай'));
    await tester.pumpAndSettle();
    expect(find.text('1,420 упай'), findsOneWidget);

    // Rewards -> Redeem cashback (-1000 points)
    await tester.tap(find.text('Алмаштыруу'));
    await tester.pumpAndSettle();
    expect(find.text('420 упай'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Rewards -> Redeem again with insufficient points -> SnackBar
    await tester.tap(find.text('Алмаштыруу'));
    await tester.pumpAndSettle();
    expect(
      find.text('Алмаштыруу үчүн упай жетишсиз. Дагы үн жаздырыңыз!'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Rewards -> Contest rules modal -> close
    final rulesBtn = find.text('Конкурс шарты');
    await tester.ensureVisible(rulesBtn);
    await tester.pumpAndSettle();
    await tester.tap(rulesBtn);
    await tester.pumpAndSettle();
    expect(find.text('Айлык байге: AirPods Pro'), findsAtLeastNWidgets(2));
    await tester.tap(find.text('Түшүнүктүү'));
    await tester.pumpAndSettle();

    // 2. Home -> "Тандаңыз" opens Tasks tab, "Баары" opens Leaderboard tab
    await tester.tap(find.text('Башкы бет'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тандаңыз'));
    await tester.pumpAndSettle();
    expect(find.text('Үн жаздыруу студиясын ачуу'), findsOneWidget);

    await tester.tap(find.text('Башкы бет'));
    await tester.pumpAndSettle();
    final allRankBtn = find.text('Баары');
    await tester.ensureVisible(allRankBtn);
    await tester.pumpAndSettle();
    await tester.tap(allRankBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Айлык'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Бөлүмдөр'));
    await tester.pumpAndSettle();
    expect(find.text('Data & AI'), findsOneWidget);

    // 3. Profile tab buttons & modals
    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();

    // Edit name dialog
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Профилди түзөтүү'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Айзат Сатыбалдиева');
    await tester.tap(find.text('Сактоо'));
    await tester.pumpAndSettle();
    expect(find.text('Айзат Сатыбалдиева'), findsOneWidget);

    // Dialect picker bottom sheet
    final dialectRow = find.text('Аймак / Диалект');
    await tester.ensureVisible(dialectRow);
    await tester.pumpAndSettle();
    await tester.tap(dialectRow);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Түштүк диалекти (Ош, Жалал-Абад, Баткен)'));
    await tester.pumpAndSettle();

    // Mic check bottom sheet
    final micCheckRow = find.text('Микрофонду текшерүү');
    await tester.ensureVisible(micCheckRow);
    await tester.pumpAndSettle();
    await tester.tap(micCheckRow);
    await tester.pumpAndSettle();
    expect(find.text('Микрофон даяр (16 кГц WAV)'), findsOneWidget);
    await tester.tap(find.text('Жабуу'));
    await tester.pumpAndSettle();

    // Backend config bottom sheet
    final apiRow = find.text('API Сервер режими');
    await tester.ensureVisible(apiRow);
    await tester.pumpAndSettle();
    await tester.tap(apiRow);
    await tester.pumpAndSettle();
    expect(find.text('API Сервер жөндөөлөрү'), findsOneWidget);
    await tester.tap(find.text('Сактоо'));
    await tester.pumpAndSettle();

    // About platform (WelcomeScreen with close button)
    final aboutRow = find.text('Платформа тууралуу');
    await tester.ensureVisible(aboutRow);
    await tester.pumpAndSettle();
    await tester.tap(aboutRow);
    await tester.pumpAndSettle();
    expect(find.text('ҮН КОШ'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'Studio pause/resume, delete take, next phrase, and MyRecordings filters work',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tempDir = Directory.systemTemp.createTempSync('unkosh_btn_test_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });

      VoiceAudioDependencies.recorderFactory = () =>
          _ButtonTestRecorder(tempDir);
      VoiceAudioDependencies.playerFactory = () => _ButtonTestPlayer();

      await tester.pumpWidget(
        UnKoshApp(showWelcomeInitially: false, repository: _mockRepo()),
      );
      await tester.pumpAndSettle();

      // Open Tasks -> Tap "Үн жаздыруу студиясын ачуу"
      await tester.tap(find.byIcon(Icons.mic_none_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Үн жаздыруу студиясын ачуу'));
      await tester.pumpAndSettle();

      // Sample pronunciation snackbar button
      await tester.tap(find.byIcon(Icons.volume_up_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('Үлгү айтылышы: табигый интонация менен так окуңуз.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Start recording -> Pause -> Resume -> Stop -> Delete take
      await tester.tap(find.byKey(const Key('central_mic_button')));
      await tester.pump();
      expect(find.text('Үн жазылууда...'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pause_resume_button')));
      await tester.pump();
      expect(find.text('Тынымда'), findsOneWidget);

      await tester.tap(find.byKey(const Key('pause_resume_button')));
      await tester.pump();
      expect(find.text('Үн жазылууда...'), findsOneWidget);

      await tester.tap(find.byKey(const Key('stop_recording_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Жок кылуу'));
      await tester.pumpAndSettle();
      expect(find.text('Жаздырууга даяр · WAV 16 кГц'), findsOneWidget);

      // Record again -> Submit -> Next phrase button on SuccessScreen
      await tester.tap(find.byKey(const Key('central_mic_button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stop_recording_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('submit_recording_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Кийинки сүйлөмгө өтүү'));
      await tester.pumpAndSettle();
      expect(find.text('4 / 10'), findsOneWidget);

      // Back to shell -> Profile -> MyRecordings -> Filter pills
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Профиль'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Менин жаздырууларым'));
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Кабыл алынды ('));
      await tester.pumpAndSettle();
      expect(find.text('«Менин балансым канча?»'), findsOneWidget);

      await tester.tap(find.textContaining('Кайра жаздыруу ('));
      await tester.pumpAndSettle();
      expect(
        find.text('«Телефон номери боюнча беш жүз сом котор.»'),
        findsOneWidget,
      );
    },
  );
}
