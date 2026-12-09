import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:un_kosh/models/voice_models.dart';
import 'package:un_kosh/services/api_service.dart';

void main() {
  group('ApiClient defaults for un_kosh_backend', () {
    test('defaults to local FastAPI baseUrl and useMockMode = false', () {
      final client = ApiClient();
      expect(client.useMockMode, isFalse);
      expect(client.baseUrl, equals('http://127.0.0.1:8000/api/v1'));
      expect(
        ApiClient.androidEmulatorFastApiBaseUrl,
        equals('http://10.0.2.2:8000/api/v1'),
      );
      client.dispose();
    });
  });

  group('ApiService matching un_kosh_backend FastAPI schemas', () {
    test('fetchPrompts, multipart uploadRecording, fetchMyRecordings, and fetchLeaderboard', () async {
      String? capturedContentType;
      String? capturedBodyText;

      final mockHttp = MockClient((request) async {
        // 1. GET /api/v1/prompts?category=STT -> List[PromptOut]
        if (request.method == 'GET' && request.url.path.endsWith('/prompts')) {
          expect(request.url.queryParameters['category'], equals('STT'));
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'id': 1,
                  'category': 'STT',
                  'text': 'Менин балансым канча?',
                  'domain': 'banking',
                  'hint': 'Кыска үн буйругу — эсептеги калдыкты текшерүү',
                  'points_reward': 10,
                  'is_active': true,
                  'created_at': '2026-12-09T03:00:00Z',
                },
              ]),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 2. POST /api/v1/recordings -> RecordingOut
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
                'id': 42,
                'user_id': 1,
                'prompt_id': 1,
                'category': 'STT',
                'prompt_text': 'Менин балансым канча?',
                'user_name': 'Нургуль Чоюбекова',
                'department': 'Маалыматтарды анализдөө бөлүмү',
                'region': 'Борбордук',
                'filename': 'unkosh_20261209_abc.wav',
                'audio_url':
                    'http://127.0.0.1:8000/uploads/wav/unkosh_20261209_abc.wav',
                'audio_path': '/uploads/wav/unkosh_20261209_abc.wav',
                'sample_rate': 16000,
                'channels': 1,
                'bit_depth': 16,
                'duration_sec': 3.45,
                'file_size_bytes': 110444,
                'normalization_engine': 'python_wave',
                'status': 'pending',
                'status_label': 'Текшерилүүдө',
                'points_awarded': 0,
                'reviewer_note': null,
                'created_at': '2026-12-09T03:05:00Z',
                'reviewed_at': null,
              }),
            ),
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 3. GET /api/v1/recordings -> List[RecordingOut]
        if (request.method == 'GET' &&
            request.url.path.endsWith('/recordings')) {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode([
                {
                  'id': 42,
                  'user_id': 1,
                  'prompt_id': 1,
                  'category': 'STT',
                  'prompt_text': 'Менин балансым канча?',
                  'user_name': 'Нургуль Чоюбекова',
                  'department': 'Маалыматтарды анализдөө бөлүмү',
                  'region': 'Борбордук',
                  'filename': 'unkosh_20261209_abc.wav',
                  'audio_url': 'http://127.0.0.1:8000/uploads/wav/unkosh_20261209_abc.wav',
                  'audio_path': '/uploads/wav/unkosh_20261209_abc.wav',
                  'sample_rate': 16000,
                  'channels': 1,
                  'bit_depth': 16,
                  'duration_sec': 3.45,
                  'file_size_bytes': 110444,
                  'normalization_engine': 'python_wave',
                  'status': 'rejected',
                  'status_label': 'Кайра жаздыруу',
                  'points_awarded': 0,
                  'created_at': '2026-12-09T03:05:00Z',
                },
              ]),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        // 4. GET /api/v1/leaderboard -> LeaderboardResponse
        if (request.method == 'GET' &&
            request.url.path.endsWith('/leaderboard')) {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'users': [
                  {
                    'rank': 1,
                    'user_id': 1,
                    'user_name': 'Нургуль Чоюбекова',
                    'department': 'Маалыматтарды анализдөө бөлүмү',
                    'region': 'Борбордук',
                    'points': 120,
                    'total_recordings': 10,
                    'approved_recordings': 9,
                    'pending_recordings': 1,
                    'total_duration_sec': 42.5,
                  },
                ],
                'departments': [
                  {
                    'rank': 1,
                    'department': 'Маалыматтарды анализдөө бөлүмү',
                    'contributors_count': 4,
                    'points': 480,
                    'total_recordings': 40,
                    'approved_recordings': 38,
                    'total_duration_sec': 170.0,
                  },
                ],
                'summary': {
                  'total_recordings': 40,
                  'approved_recordings': 38,
                  'pending_recordings': 2,
                  'rejected_recordings': 0,
                  'total_duration_sec': 170.0,
                  'total_contributors': 4,
                  'total_points_awarded': 480,
                },
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }

        return http.Response('Not Found', 404);
      });

      final api = ApiService(
        client: ApiClient(
          baseUrl: 'http://127.0.0.1:8000/api/v1',
          useMockMode: false,
          httpClient: mockHttp,
        ),
      );

      final prompts = await api.fetchPrompts(category: 'STT');
      expect(prompts.single.id, equals('1'));
      expect(prompts.single.text, equals('Менин балансым канча?'));
      expect(
        prompts.single.hint,
        equals('Кыска үн буйругу — эсептеги калдыкты текшерүү'),
      );

      final tempDir = Directory.systemTemp.createTempSync('unkosh_backend_t_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final wavFile = File(p.join(tempDir.path, 'voice_16k.wav'))
        ..writeAsBytesSync(List<int>.filled(88, 7));

      final uploaded = await api.uploadRecording(
        wavFile: wavFile,
        promptId: '1',
        category: 'STT',
        durationSec: 3.45,
        metadata: const {
          'user_name': 'Нургуль Чоюбекова',
          'department': 'Маалыматтарды анализдөө бөлүмү',
          'region': 'Борбордук',
          'prompt_text': 'Менин балансым канча?',
        },
      );

      expect(capturedContentType, startsWith('multipart/form-data;'));
      expect(capturedBodyText, contains('name="prompt_id"'));
      expect(capturedBodyText, contains('name="prompt_text"'));
      expect(capturedBodyText, contains('name="user_name"'));
      expect(capturedBodyText, contains('name="department"'));
      expect(capturedBodyText, contains('name="region"'));
      expect(uploaded.id, equals('42'));
      expect(
        uploaded.audioUrl,
        equals('http://127.0.0.1:8000/uploads/wav/unkosh_20261209_abc.wav'),
      );
      expect(
        uploaded.status,
        equals(RecordingVerificationStatus.pendingReview),
      );

      final recs = await api.fetchMyRecordings();
      expect(recs.single.id, equals('42'));
      expect(
        recs.single.status,
        equals(RecordingVerificationStatus.needsRerecord),
      );

      final usersLb = await api.fetchLeaderboard('weekly');
      expect(usersLb.single.userName, equals('Нургуль Чоюбекова'));
      expect(usersLb.single.region, equals('Борбордук'));

      final deptLb = await api.fetchLeaderboard('departments');
      expect(
        deptLb.single.department,
        equals('Маалыматтарды анализдөө бөлүмү'),
      );
      expect(deptLb.single.points, equals(480));
    });

    test(
      'surfaces graceful Kyrgyz message when local server is unreachable',
      () async {
        final unreachableHttp = MockClient((_) async {
          throw const SocketException('Connection refused');
        });

        final api = ApiService(
          client: ApiClient(
            baseUrl: 'http://127.0.0.1:8000/api/v1',
            useMockMode: false,
            httpClient: unreachableHttp,
          ),
        );

        await expectLater(
          api.fetchPrompts(category: 'STT'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.isConnectionError, 'isConnectionError', isTrue)
                .having(
                  (e) => e.messageKy,
                  'messageKy',
                  contains('Локалдык FastAPI серверге'),
                ),
          ),
        );
      },
    );
  });
}
