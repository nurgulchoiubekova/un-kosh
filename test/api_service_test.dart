import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:un_kosh/models/voice_models.dart';
import 'package:un_kosh/services/api_service.dart';

void main() {
  group('ApiService (Mock/Offline Mode)', () {
    test(
      'loginEmployee, fetchPrompts, uploadRecording, and fetchLeaderboard',
      () async {
        final api = ApiService(
          client: ApiClient(useMockMode: true, mockLatency: Duration.zero),
        );

        final session = await api.loginEmployee('n.choiubekova', '123456');
        expect(session.jwtToken, startsWith('mock_jwt_mbank_'));
        expect(session.profile.fullName, equals('Нургуль Чоюбекова'));

        final sttPrompts = await api.fetchPrompts(category: 'stt');
        expect(sttPrompts.length, equals(10));

        final ttsPrompts = await api.fetchPrompts(category: 'tts');
        expect(ttsPrompts.length, equals(5));

        final tempDir = Directory.systemTemp.createTempSync('unkosh_api_mock_');
        addTearDown(() => tempDir.deleteSync(recursive: true));
        final wavFile = File(p.join(tempDir.path, 'take.wav'))
          ..writeAsBytesSync(List<int>.filled(64, 1));

        final uploaded = await api.uploadRecording(
          wavFile: wavFile,
          promptId: 'stt_4',
          category: 'stt',
          durationSec: 4.2,
          metadata: const {
            'gender': 'female',
            'ageGroup': '25-34',
            'region': 'Борбордук',
            'deviceInfo': 'TestRunner',
          },
        );

        expect(
          uploaded.status,
          equals(RecordingVerificationStatus.pendingReview),
        );
        expect(uploaded.points, equals(10));
        expect(uploaded.localAudioPath, equals(wavFile.path));

        final myRecordings = await api.fetchMyRecordings();
        expect(myRecordings.first.id, equals(uploaded.id));

        final leaderboard = await api.fetchLeaderboard('weekly');
        expect(leaderboard.first.shortName, equals('Азамат Т.'));
      },
    );
  });

  group('ApiService (Real REST HTTP Mode via MockClient)', () {
    test('executes loginEmployee, GET endpoints, and multipart/form-data .wav upload', () async {
      String? capturedAuthHeader;
      String? capturedContentType;
      String? capturedBodyText;

      final mockHttp = MockClient((request) async {
        capturedAuthHeader = request.headers[HttpHeaders.authorizationHeader];

        if (request.method == 'POST' &&
            request.url.path.endsWith('/auth/login')) {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'access_token': 'jwt_live_token_99',
                'token_type': 'Bearer',
                'user': {
                  'id': 'emp_99',
                  'full_name': 'Нургуль Чоюбекова',
                  'display_name': 'Нургул Асанова',
                  'department': 'Data & AI',
                  'region': 'Борбордук',
                },
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'GET' && request.url.path.endsWith('/prompts')) {
          expect(request.url.queryParameters['category'], equals('stt'));
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'category': 'stt',
                'items': [
                  {
                    'id': 'stt_1',
                    'category': 'stt',
                    'text': 'Эсебимдеги калдыкты текшерип берчи.',
                    'topic_tag': 'Баланс',
                    'points': 10,
                  },
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'POST' &&
            request.url.path.endsWith('/recordings')) {
          capturedContentType = request.headers['content-type'];
          capturedBodyText = utf8.decode(
            request.bodyBytes,
            allowMalformed: true,
          );
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'id': 'rec_server_501',
                'phrase_id': 'stt_1',
                'category': 'stt',
                'text': 'Эсебимдеги калдыкты текшерип берчи.',
                'date_label': '08.12.2026',
                'duration_seconds': 3.7,
                'status': 'pendingReview',
                'points': 10,
                'audio_url': '/api/v1/recordings/rec_server_501/audio',
              }),
            ),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        if (request.method == 'GET' &&
            request.url.path.endsWith('/leaderboard')) {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'period': 'weekly',
                'items': [
                  {
                    'rank': 1,
                    'name': 'Азамат Токтосунов',
                    'short_name': 'Азамат Т.',
                    'initials': 'АТ',
                    'recordings_count': 350,
                    'points': 3500,
                    'avatar_tone': 'gold',
                  },
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response.bytes(
          utf8.encode(jsonEncode({'detail': 'Серверде ката кетти'})),
          500,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final api = ApiService(
        client: ApiClient(
          baseUrl: 'https://api.unkosh.mbank.kg/v1',
          useMockMode: false,
          httpClient: mockHttp,
        ),
      );

      // 1. Login caches JWT token
      final auth = await api.loginEmployee('emp_99', '7788');
      expect(auth.jwtToken, equals('jwt_live_token_99'));

      // 2. Subsequent GET sends Bearer token
      final prompts = await api.fetchPrompts(category: 'stt');
      expect(capturedAuthHeader, equals('Bearer jwt_live_token_99'));
      expect(
        prompts.single.text,
        equals('Эсебимдеги калдыкты текшерип берчи.'),
      );

      // 3. Multipart WAV upload sends file + speaker metadata
      final tempDir = Directory.systemTemp.createTempSync('unkosh_http_wav_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final wavFile = File(p.join(tempDir.path, 'sample_16k.wav'))
        ..writeAsBytesSync(List<int>.filled(88, 7));

      final uploaded = await api.uploadRecording(
        wavFile: wavFile,
        promptId: 'stt_1',
        category: 'stt',
        durationSec: 3.7,
        metadata: const {
          'gender': 'female',
          'ageGroup': '25-34',
          'region': 'Түндүк',
          'deviceInfo': 'iOS 26',
        },
      );

      expect(capturedContentType, startsWith('multipart/form-data; boundary='));
      expect(capturedBodyText, contains('name="prompt_id"'));
      expect(capturedBodyText, contains('name="age_group"'));
      expect(capturedBodyText, contains('25-34'));
      expect(capturedBodyText, contains('Түндүк'));
      expect(capturedBodyText, contains('filename="sample_16k.wav"'));
      expect(uploaded.id, equals('rec_server_501'));
      expect(
        uploaded.status,
        equals(RecordingVerificationStatus.pendingReview),
      );

      // 4. Leaderboard GET
      final lb = await api.fetchLeaderboard('weekly');
      expect(lb.single.points, equals(3500));

      // 5. Server 500 surfaces Kyrgyz ApiException
      await expectLater(
        api.fetchMyRecordings(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.messageKy,
            'messageKy',
            equals('Серверде ката кетти'),
          ),
        ),
      );
    });
  });
}
