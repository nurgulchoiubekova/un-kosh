import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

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
  String? lastLoadedUrl;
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
  Future<Duration?> setAudioUrl(String url) async {
    lastLoadedUrl = url;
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

    // Tasks tab fetches STT and TTS prompts matching un_kosh_backend
    await tester.tap(find.byIcon(Icons.mic_none_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('«Менин балансым канча?»'), findsOneWidget);

    await tester.tap(find.text('Текстти окуу (TTS)').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('МБАНКтын үн жардамчысы'), findsOneWidget);

    // Leaderboard tab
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

  testWidgets('Real WAV recording lifecycle uploads via ApiService (+10 STT) '
      'and replays in MyRecordingsScreen', (WidgetTester tester) async {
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
      UnKoshApp(showWelcomeInitially: false, repository: _createFastMockRepo()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Кыска фразалар (STT)').first);
    await tester.pumpAndSettle();

    expect(find.text('00:00.0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('central_mic_button')));
    await tester.pump();
    expect(find.text('Үн жазылууда...'), findsOneWidget);

    final firstWavPath = lastRecorder.lastCreatedPath!;
    expect(File(firstWavPath).existsSync(), isTrue);

    await tester.tap(find.byKey(const Key('stop_recording_button')));
    await tester.pumpAndSettle();
    expect(find.text('Аудио текшерүү'), findsOneWidget);

    await tester.tap(find.text('Кайра жаздыруу'));
    await tester.pumpAndSettle();
    expect(File(firstWavPath).existsSync(), isFalse);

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

    expect(find.text('Үнүң ийгиликтүү жөнөтүлдү!'), findsOneWidget);
    expect(find.text('+10 упай (Текшерилүүдө)'), findsOneWidget);

    await tester.tap(find.text('Менин жаздырууларым'));
    await tester.pumpAndSettle();

    expect(find.text('Баары (4)'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pump();
    expect(players.last.lastLoadedFilePath, equals(secondWavPath));

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Башкы бет'));
    await tester.pumpAndSettle();

    expect(find.text('+55 текшерилүүдө'), findsOneWidget);
    expect(find.text('Бүгүнкү план: 13 / 20'), findsOneWidget);
  });

  testWidgets(
    'Shows graceful Kyrgyz fallback banner and snackbar when local FastAPI server is unreachable',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final unreachableClient = MockClient((_) async {
        throw const SocketException('Connection refused');
      });

      final repo = VoiceRepository(
        apiService: ApiService(
          client: ApiClient(
            baseUrl: 'http://127.0.0.1:8000/api/v1',
            useMockMode: false,
            httpClient: unreachableClient,
          ),
        ),
      );

      await tester.pumpWidget(
        UnKoshApp(showWelcomeInitially: false, repository: repo),
      );
      await tester.pumpAndSettle();

      // Home screen shows non-blocking Kyrgyz warning banner with "Кайра" button
      expect(find.textContaining('Локалдык FastAPI серверге'), findsOneWidget);

      // Opening Leaderboard shows graceful Kyrgyz fallback message + retry CTA
      await tester.tap(find.text('Рейтинг'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Локалдык FastAPI серверге'), findsWidgets);
      expect(find.text('Кайра жүктөө'), findsOneWidget);
    },
  );

  testWidgets(
    'TasksScreen scrolls smoothly (touch & mouse drag) through all live FastAPI prompts',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final livePrompts = List<Map<String, dynamic>>.generate(
        10,
        (i) => <String, dynamic>{
          'id': i + 1,
          'category': 'STT',
          'text': i == 9
              ? 'Бүгүн Бишкекте аба ырайы кандай болот?'
              : 'Банктык тест сүйлөмү №${i + 1}',
          'difficulty': 'easy',
          'points': 10,
          'points_reward': 10,
          'domain': i == 9 ? 'Күнүмдүк' : 'Банк',
          'hint': 'Табигый интонация менен окуңуз.',
          'is_active': true,
        },
      );

      final liveClient = MockClient((request) async {
        final bytes = switch (request.url.path) {
          '/api/v1/prompts' => utf8.encode(jsonEncode(livePrompts)),
          '/api/v1/leaderboard' => utf8.encode(
            jsonEncode({
              'period': 'weekly',
              'top_users': <Map<String, dynamic>>[],
              'top_departments': <Map<String, dynamic>>[],
            }),
          ),
          '/api/v1/recordings' => utf8.encode(jsonEncode(<dynamic>[])),
          _ => utf8.encode('{}'),
        };
        return http.Response.bytes(
          bytes,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = VoiceRepository(
        apiService: ApiService(
          client: ApiClient(
            baseUrl: 'http://127.0.0.1:8000/api/v1',
            useMockMode: false,
            httpClient: liveClient,
          ),
        ),
      );

      await tester.pumpWidget(
        UnKoshApp(showWelcomeInitially: false, repository: repo),
      );
      await tester.pumpAndSettle();

      // Switch to Tasks tab ("Тапшырмалар")
      await tester.tap(find.byIcon(Icons.mic_none_rounded).first);
      await tester.pumpAndSettle();

      expect(find.text('Серверден'), findsOneWidget);
      expect(find.text('«Банктык тест сүйлөмү №1»'), findsOneWidget);

      // Drag with mouse pointer device to verify Web/macOS mouse drag scrolling
      final listFinder = find.byKey(const Key('tasks_scroll_view'));
      await tester.drag(
        listFinder,
        const Offset(0, -500),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('«Бүгүн Бишкекте аба ырайы кандай болот?»'),
        250,
        scrollable: find.descendant(
          of: listFinder,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('«Бүгүн Бишкекте аба ырайы кандай болот?»'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Onboarding & Consent syncs real 0-state, admin approvals, and reviewer_note',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      var adminReviewed = false;
      final nowIso = DateTime.now().toUtc().toIso8601String();

      final mockFastApi = MockClient((request) async {
        final bytes = switch (request.url.path) {
          '/api/v1/prompts' => utf8.encode(
            jsonEncode([
              {
                'id': 1,
                'category': 'STT',
                'text': 'Менин балансым канча?',
                'points': 10,
                'points_reward': 10,
                'domain': 'banking',
                'created_at': nowIso,
              },
            ]),
          ),
          '/api/v1/leaderboard' => utf8.encode(
            jsonEncode({
              'users': adminReviewed
                  ? [
                      {
                        'rank': 1,
                        'user_id': 1,
                        'user_name': 'Азамат Токтосунов',
                        'department': 'Санариптик банкинг бөлүмү',
                        'region': 'Бишкек',
                        'points': 10,
                        'total_recordings': 3,
                        'approved_recordings': 1,
                        'pending_recordings': 1,
                        'total_duration_sec': 9.5,
                      },
                    ]
                  : <Map<String, dynamic>>[],
              'departments': <Map<String, dynamic>>[],
              'summary': {
                'total_recordings': adminReviewed ? 3 : 0,
                'approved_recordings': adminReviewed ? 1 : 0,
                'pending_recordings': adminReviewed ? 1 : 0,
                'rejected_recordings': adminReviewed ? 1 : 0,
                'total_duration_sec': adminReviewed ? 9.5 : 0.0,
                'total_contributors': adminReviewed ? 1 : 0,
                'total_points_awarded': adminReviewed ? 10 : 0,
              },
            }),
          ),
          '/api/v1/recordings' => utf8.encode(
            jsonEncode(
              adminReviewed
                  ? [
                      {
                        'id': 101,
                        'prompt_id': 1,
                        'category': 'STT',
                        'prompt_text': 'Менин балансым канча?',
                        'user_name': 'Азамат Токтосунов',
                        'department': 'Санариптик банкинг бөлүмү',
                        'region': 'Бишкек',
                        'filename': 'rec1.wav',
                        'audio_url': 'http://127.0.0.1:8000/uploads/rec1.wav',
                        'audio_path': '/uploads/rec1.wav',
                        'sample_rate': 16000,
                        'channels': 1,
                        'bit_depth': 16,
                        'duration_sec': 2.8,
                        'file_size_bytes': 89600,
                        'normalization_engine': 'wave',
                        'status': 'approved',
                        'status_label': 'Кабыл алынды',
                        'points_awarded': 10,
                        'created_at': nowIso,
                      },
                      {
                        'id': 102,
                        'prompt_id': 11,
                        'category': 'TTS',
                        'prompt_text': 'МБАНКтын үн жардамчысы.',
                        'user_name': 'Азамат Токтосунов',
                        'department': 'Санариптик банкинг бөлүмү',
                        'region': 'Бишкек',
                        'filename': 'rec2.wav',
                        'audio_url': 'http://127.0.0.1:8000/uploads/rec2.wav',
                        'audio_path': '/uploads/rec2.wav',
                        'sample_rate': 16000,
                        'channels': 1,
                        'bit_depth': 16,
                        'duration_sec': 4.1,
                        'file_size_bytes': 131200,
                        'normalization_engine': 'wave',
                        'status': 'pending',
                        'status_label': 'Текшерилүүдө',
                        'points_awarded': 0,
                        'created_at': nowIso,
                      },
                      {
                        'id': 103,
                        'prompt_id': 2,
                        'category': 'STT',
                        'prompt_text': 'Акыркы которууну көрсөт.',
                        'user_name': 'Азамат Токтосунов',
                        'department': 'Санариптик банкинг бөлүмү',
                        'region': 'Бишкек',
                        'filename': 'rec3.wav',
                        'audio_url': 'http://127.0.0.1:8000/uploads/rec3.wav',
                        'audio_path': '/uploads/rec3.wav',
                        'sample_rate': 16000,
                        'channels': 1,
                        'bit_depth': 16,
                        'duration_sec': 2.6,
                        'file_size_bytes': 83200,
                        'normalization_engine': 'wave',
                        'status': 'rejected',
                        'status_label': 'Кайра жаздыруу',
                        'points_awarded': 0,
                        'reviewer_note':
                            'Фондо ызы-чуу бар, тынч жерден кайра жаздырыңыз.',
                        'created_at': nowIso,
                      },
                    ]
                  : <Map<String, dynamic>>[],
            ),
          ),
          _ => utf8.encode('{}'),
        };
        return http.Response.bytes(
          bytes,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = VoiceRepository(
        apiService: ApiService(
          client: ApiClient(
            baseUrl: 'http://127.0.0.1:8000/api/v1',
            useMockMode: false,
            httpClient: mockFastApi,
          ),
        ),
      );

      await tester.pumpWidget(
        UnKoshApp(
          showWelcomeInitially: true,
          requireOnboarding: true,
          repository: repo,
        ),
      );

      await tester.tap(find.text('Баштоо'));
      await tester.pumpAndSettle();

      // Contributor Onboarding & Consent screen
      expect(find.text('Катышуучунун профили'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('onboarding_name_input')),
        'Азамат Токтосунов',
      );
      await tester.tap(find.text('Санариптик банкинг бөлүмү'));
      await tester.pump();
      final consentFinder = find.byKey(const Key('onboarding_consent_tile'));
      await tester.ensureVisible(consentFinder);
      await tester.pumpAndSettle();
      await tester.tap(consentFinder);
      await tester.pump();

      final continueFinder = find.byKey(
        const Key('onboarding_continue_button'),
      );
      await tester.ensureVisible(continueFinder);
      await tester.pumpAndSettle();
      await tester.tap(continueFinder);
      await tester.pumpAndSettle();

      // Fresh 0-state matching empty /admin panel
      expect(find.text('Азамат Токтосунов'), findsOneWidget);
      expect(find.text('0 упай'), findsOneWidget);
      expect(find.text('+0 текшерилүүдө'), findsOneWidget);
      expect(find.text('Бүгүнкү план: 0 / 20'), findsOneWidget);
      expect(find.textContaining('Азырынча рейтинг бош'), findsOneWidget);

      // Simulate Admin reviewing recordings in http://127.0.0.1:8000/admin
      adminReviewed = true;

      // Switch to Profile tab -> triggers live backend sync
      await tester.tap(find.text('Профиль'));
      await tester.pumpAndSettle();

      expect(
        find.text('MBANK Кызматкери • Санариптик банкинг бөлүмү'),
        findsOneWidget,
      );

      // Open My Recordings and verify admin's reviewer_note on rejected item
      await tester.tap(find.text('Менин жаздырууларым'));
      await tester.pumpAndSettle();

      expect(find.text('Баары (3)'), findsOneWidget);
      expect(find.text('Кабыл алынды (1)'), findsOneWidget);
      expect(find.text('Текшерилүүдө (1)'), findsOneWidget);
      expect(find.text('Кайра жаздыруу (1)'), findsOneWidget);
      expect(
        find.text(
          'Модератор: Фондо ызы-чуу бар, тынч жерден кайра жаздырыңыз.',
        ),
        findsOneWidget,
      );

      // Return to Home tab and verify approved (10) & pending (+20) points synced
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Башкы бет'));
      await tester.pumpAndSettle();

      expect(find.text('10 упай'), findsAtLeastNWidgets(2));
      expect(find.text('+20 текшерилүүдө'), findsOneWidget);
      expect(find.text('Бүгүнкү план: 2 / 20'), findsOneWidget);
      expect(find.text('Азамат Т.'), findsWidgets);
    },
  );

  testWidgets(
    'Muras (INTERVIEW) flow: Home banner -> 3rd tab (7 prompts) -> 00:00 / 03:00 timer -> elder metadata (+50 pending points)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final tempDir = Directory.systemTemp.createTempSync('unkosh_muras_test_');
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      VoiceAudioDependencies.recorderFactory = () =>
          _TestWavRecorderService(tempDir);
      VoiceAudioDependencies.playerFactory = () => _TestWavPlayerService();

      final repo = _createFastMockRepo();
      await tester.pumpWidget(
        UnKoshApp(showWelcomeInitially: false, repository: repo),
      );
      await tester.pumpAndSettle();

      // 1. Home Screen features "Чоң энемден интервью • Мурас" card (+50 упай)
      expect(find.text('Чоң энемден интервью • Мурас'), findsOneWidget);
      expect(
        find.text(
          'Улуу муундун үнүн жана тарыхын санарип архивге сактап калыңыз (+50 упай)',
        ),
        findsOneWidget,
      );

      final bannerFinder = find.byKey(const Key('home_muras_interview_banner'));
      await tester.ensureVisible(bannerFinder);
      await tester.pumpAndSettle();
      await tester.tap(bannerFinder);
      await tester.pumpAndSettle();

      // 2. Directly opens Tasks Screen 3rd tab: "Мурас (Интервью)" with 7 elder questions
      expect(find.text('Мурас маек суроолору (7)'), findsOneWidget);
      expect(
        find.text('«Балалыгыңыздагы эң эсте калган окуя кайсы?»'),
        findsOneWidget,
      );

      // Tap the first interview question to launch the recording studio
      await tester.tap(
        find.text('«Балалыгыңыздагы эң эсте калган окуя кайсы?»'),
      );
      await tester.pumpAndSettle();

      // 3. Verify extended 3-minute timer (00:00 / 03:00)
      expect(find.text('00:00 / 03:00'), findsOneWidget);

      await tester.tap(find.byKey(const Key('central_mic_button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('stop_recording_button')));
      await tester.pumpAndSettle();

      // 4. Verify optional elder metadata selectors on Preview/Submit screen
      expect(find.text('Маек тууралуу маалымат (ыктыярдуу)'), findsOneWidget);

      final ageChip = find.text('70–80');
      await tester.ensureVisible(ageChip);
      await tester.pumpAndSettle();
      await tester.tap(ageChip);
      await tester.pump();

      final regionChip = find.text('Нарын');
      await tester.ensureVisible(regionChip);
      await tester.pumpAndSettle();
      await tester.tap(regionChip);
      await tester.pump();

      final summaryInput = find.byKey(const Key('interview_summary_input'));
      await tester.ensureVisible(summaryInput);
      await tester.pumpAndSettle();
      await tester.enterText(
        summaryInput,
        'Чоң энемдин жайлоодогу балалык эскерүүсү',
      );
      await tester.pump();

      // Submit recording and verify +50 pending points
      await tester.tap(find.byKey(const Key('submit_recording_button')));
      await tester.pumpAndSettle();

      expect(find.text('Үнүң ийгиликтүү жөнөтүлдү!'), findsOneWidget);
      expect(find.text('+50 упай (Текшерилүүдө)'), findsOneWidget);

      // Verify elder metadata is persisted and visible in MyRecordingsScreen
      await tester.tap(find.text('Менин жаздырууларым'));
      await tester.pumpAndSettle();

      expect(find.text('Жашы: 70–80 • Аймагы: Нарын'), findsOneWidget);
      expect(
        find.text('Чоң энемдин жайлоодогу балалык эскерүүсү'),
        findsOneWidget,
      );

      // Return to Home Dashboard and confirm +50 pending points added (45 + 50 = 95)
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Башкы бет'));
      await tester.pumpAndSettle();
      expect(find.text('+95 текшерилүүдө'), findsOneWidget);
    },
  );
}
