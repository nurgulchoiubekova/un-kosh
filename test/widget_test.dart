import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:record/record.dart';
import 'package:un_kosh/main.dart';
import 'package:un_kosh/repositories/voice_repository.dart';
import 'package:un_kosh/services/api_service.dart';
import 'package:un_kosh/services/voice_audio_service.dart';

class _TestWavRecorderService implements VoiceAudioRecorderService {
  _TestWavRecorderService(this.tempDir);

  final Directory tempDir;
  final StreamController<Amplitude> amplitudeController =
      StreamController<Amplitude>.broadcast();

  int _counter = 0;
  String? lastCreatedPath;
  final List<String> deletedPaths = <String>[];
  bool isPaused = false;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<String> startWav16kMonoRecording({String prefix = 'unkosh'}) async {
    _counter++;
    final filePath = p.join(tempDir.path, '${prefix}_test_$_counter.wav');
    File(filePath).writeAsBytesSync(List<int>.filled(44, 0));
    lastCreatedPath = filePath;
    isPaused = false;
    return filePath;
  }

  @override
  Stream<Amplitude> onAmplitudeChanged(Duration interval) =>
      amplitudeController.stream;

  @override
  Future<void> pause() async {
    isPaused = true;
  }

  @override
  Future<void> resume() async {
    isPaused = false;
  }

  @override
  Future<String?> stop() async => lastCreatedPath;

  @override
  Future<void> deleteRecordingFile(String? filePath) async {
    if (filePath == null) return;
    deletedPaths.add(filePath);
    final f = File(filePath);
    if (f.existsSync()) {
      f.deleteSync();
    }
  }

  @override
  Future<void> dispose() async {
    if (!amplitudeController.isClosed) {
      unawaited(amplitudeController.close());
    }
  }
}

class _TestWavPlayerService implements VoiceAudioPlayerService {
  final StreamController<Duration> _posCtrl =
      StreamController<Duration>.broadcast();
  final StreamController<Duration?> _durCtrl =
      StreamController<Duration?>.broadcast();
  final StreamController<VoicePlaybackState> _stateCtrl =
      StreamController<VoicePlaybackState>.broadcast();

  String? lastLoadedFilePath;
  int playCallCount = 0;

  @override
  Stream<Duration> get positionStream => _posCtrl.stream;

  @override
  Stream<Duration?> get durationStream => _durCtrl.stream;

  @override
  Stream<VoicePlaybackState> get playbackStateStream => _stateCtrl.stream;

  @override
  Future<Duration?> setFilePath(String filePath) async {
    lastLoadedFilePath = filePath;
    const dur = Duration(milliseconds: 2400);
    _durCtrl.add(dur);
    return dur;
  }

  @override
  Future<void> play() async {
    playCallCount++;
    _stateCtrl.add(
      const VoicePlaybackState(isPlaying: true, isCompleted: false),
    );
    _posCtrl.add(const Duration(milliseconds: 900));
  }

  @override
  Future<void> pause() async {
    _stateCtrl.add(
      const VoicePlaybackState(isPlaying: false, isCompleted: false),
    );
  }

  @override
  Future<void> stop() async {
    _stateCtrl.add(
      const VoicePlaybackState(isPlaying: false, isCompleted: false),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    _posCtrl.add(position);
  }

  @override
  Future<void> dispose() async {
    unawaited(_posCtrl.close());
    unawaited(_durCtrl.close());
    unawaited(_stateCtrl.close());
  }
}

VoiceRepository _createFastMockRepo() {
  return VoiceRepository(
    apiService: ApiService(
      client: ApiClient(
        useMockMode: true,
        mockLatency: const Duration(milliseconds: 10),
      ),
    ),
  );
}

void main() {
  tearDown(VoiceAudioDependencies.resetToReal);

  testWidgets('Welcome screen transitions to 5-tab MBANK navigation shell', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(UnKoshApp(repository: _createFastMockRepo()));

    expect(find.text('ҮН КОШ'), findsOneWidget);
    expect(find.text('Кыргыз тилинин келечегине үнүңдү кош!'), findsOneWidget);

    await tester.tap(find.text('Баштоо'));
    await tester.pumpAndSettle();

    expect(find.text('Башкы бет'), findsOneWidget);
    expect(find.text('Тапшырмалар'), findsWidgets);
    expect(find.text('Рейтинг'), findsOneWidget);
    expect(find.text('Сыйлыктар'), findsOneWidget);
    expect(find.text('Профиль'), findsOneWidget);

    expect(find.text('Салам!'), findsOneWidget);
    expect(find.text('Бүгүнкү план: 12 / 20'), findsOneWidget);
    expect(find.text('+45 текшерилүүдө'), findsOneWidget);

    // Tasks tab fetches STT and TTS prompts via ApiService
    await tester.tap(find.byIcon(Icons.mic_none_rounded).first);
    await tester.pumpAndSettle();
    expect(
      find.text('«Менин картама 500 сом которуп коюңузчу.»'),
      findsOneWidget,
    );

    await tester.tap(find.text('Текстти окуу (TTS)').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('MBANK санариптик экосистемасы'),
      findsOneWidget,
    );

    // Leaderboard tab fetches via ApiService
    await tester.tap(find.text('Рейтинг'));
    await tester.pumpAndSettle();
    expect(find.text('Топ-10 катышуучу'), findsOneWidget);
    expect(find.text('Азамат Т.'), findsWidgets);

    // Rewards & Profile
    await tester.tap(find.text('Сыйлыктар'));
    await tester.pumpAndSettle();
    expect(find.text('7 күн катары менен'), findsOneWidget);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(find.text('Нургуль Чоюбекова'), findsOneWidget);
    expect(find.text('API Сервер режими'), findsOneWidget);
  });

  testWidgets(
    'Real WAV recording lifecycle uploads via ApiService (+10 STT / +20 TTS) '
    'and replays in MyRecordingsScreen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tempDir = Directory.systemTemp.createTempSync('unkosh_wav_test_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      late _TestWavRecorderService lastRecorder;
      final players = <_TestWavPlayerService>[];

      VoiceAudioDependencies.recorderFactory = () {
        lastRecorder = _TestWavRecorderService(tempDir);
        return lastRecorder;
      };
      VoiceAudioDependencies.playerFactory = () {
        final p = _TestWavPlayerService();
        players.add(p);
        return p;
      };

      await tester.pumpWidget(
        UnKoshApp(
          showWelcomeInitially: false,
          repository: _createFastMockRepo(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Open STT Voice Recording Studio -> fetches prompts via ApiService
      await tester.tap(find.text('Кыска фразалар (STT)').first);
      await tester.pumpAndSettle();

      expect(find.text('00:00.0'), findsOneWidget);
      expect(find.text('Жаздырууга даяр · WAV 16 кГц'), findsOneWidget);

      // 2. Record first take
      await tester.tap(find.byKey(const Key('central_mic_button')));
      await tester.pump();
      expect(find.text('Үн жазылууда...'), findsOneWidget);

      final firstWavPath = lastRecorder.lastCreatedPath!;
      expect(File(firstWavPath).existsSync(), isTrue);

      lastRecorder.amplitudeController.add(
        Amplitude(current: -14.0, max: -2.0),
      );
      await tester.pump(const Duration(milliseconds: 120));

      // 3. Stop -> opens Audio Preview
      await tester.tap(find.byKey(const Key('stop_recording_button')));
      await tester.pumpAndSettle();
      expect(find.text('Аудио текшерүү'), findsOneWidget);

      // 4. Re-record deletes temp .wav file
      await tester.tap(find.text('Кайра жаздыруу'));
      await tester.pumpAndSettle();
      expect(File(firstWavPath).existsSync(), isFalse);

      // 5. Record second take, preview playback, and upload via ApiService ("Жөнөтүү")
      await tester.tap(find.byKey(const Key('central_mic_button')));
      await tester.pump();
      final secondWavPath = lastRecorder.lastCreatedPath!;

      await tester.tap(find.byKey(const Key('stop_recording_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('preview_play_pause_button')));
      await tester.pump();
      expect(players.last.playCallCount, equals(1));

      await tester.tap(find.byKey(const Key('submit_recording_button')));
      await tester.pumpAndSettle();

      // 6. Submission Success screen -> open My Recordings (fetched via ApiService)
      expect(find.text('Үнүң ийгиликтүү жөнөтүлдү!'), findsOneWidget);
      expect(find.text('+10 упай (Текшерилүүдө)'), findsOneWidget);

      await tester.tap(find.text('Менин жаздырууларым'));
      await tester.pumpAndSettle();

      expect(find.text('Баары (49)'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
      await tester.pump();
      expect(players.last.lastLoadedFilePath, equals(secondWavPath));

      // 7. Return to Home Dashboard and verify +10 pending points & daily goal 13 / 20
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Башкы бет'));
      await tester.pumpAndSettle();

      expect(find.text('+55 текшерилүүдө'), findsOneWidget);
      expect(find.text('Бүгүнкү план: 13 / 20'), findsOneWidget);
    },
  );

  testWidgets('Displays Kyrgyz error snackbar when API request fails', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final failingClient = MockClient((_) async {
      return http.Response.bytes(
        utf8.encode(
          jsonEncode({'detail': 'Сервер убактылуу жеткиликсиз (503)'}),
        ),
        503,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final failingRepo = VoiceRepository(
      apiService: ApiService(
        client: ApiClient(useMockMode: false, httpClient: failingClient),
      ),
    );

    await tester.pumpWidget(
      UnKoshApp(showWelcomeInitially: false, repository: failingRepo),
    );
    await tester.pumpAndSettle();

    // Open Leaderboard tab -> triggers failing GET /leaderboard -> shows Kyrgyz SnackBar & retry button
    await tester.tap(find.text('Рейтинг'));
    await tester.pumpAndSettle();

    expect(find.text('Сервер убактылуу жеткиликсиз (503)'), findsWidgets);
    expect(find.text('Кайра жүктөө'), findsOneWidget);
  });
}
