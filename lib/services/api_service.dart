import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../data/kyrgyz_phrases_data.dart';
import '../models/voice_models.dart';

// Top-level background isolate parsers (following flutter-use-http-package best practices)
List<VoicePhrase> _parsePromptsJson(String responseBody) {
  final decoded = jsonDecode(responseBody);
  final rawList = switch (decoded) {
    {'items': final List<dynamic> items} => items,
    final List<dynamic> list => list,
    _ => const <dynamic>[],
  };
  return rawList
      .whereType<Map<String, dynamic>>()
      .map(VoicePhrase.fromJson)
      .toList();
}

List<RecordedSubmission> _parseRecordingsJson(String responseBody) {
  final decoded = jsonDecode(responseBody);
  final rawList = switch (decoded) {
    {'items': final List<dynamic> items} => items,
    final List<dynamic> list => list,
    _ => const <dynamic>[],
  };
  return rawList
      .whereType<Map<String, dynamic>>()
      .map(RecordedSubmission.fromJson)
      .toList();
}

List<LeaderboardEntry> _parseLeaderboardJson(String responseBody) {
  final decoded = jsonDecode(responseBody);
  final rawList = switch (decoded) {
    {'items': final List<dynamic> items} => items,
    final List<dynamic> list => list,
    _ => const <dynamic>[],
  };
  return rawList
      .whereType<Map<String, dynamic>>()
      .map(LeaderboardEntry.fromJson)
      .toList();
}

/// Centralized HTTP client configuration for "ҮН КОШ" REST API with
/// JWT bearer authentication and offline/mock fallback toggle.
class ApiClient {
  ApiClient({
    this.baseUrl = defaultProductionBaseUrl,
    this.useMockMode = true,
    this.mockLatency = const Duration(milliseconds: 120),
    this.requestTimeout = const Duration(seconds: 20),
    http.Client? httpClient,
    this.jwtToken,
  }) : _httpClient = httpClient ?? http.Client();

  static const String defaultProductionBaseUrl =
      'https://api.unkosh.mbank.kg/v1';
  static const String defaultLocalFastApiBaseUrl =
      'http://127.0.0.1:8000/api/v1';
  static const String androidEmulatorFastApiBaseUrl =
      'http://10.0.2.2:8000/api/v1';

  String baseUrl;
  bool useMockMode;
  Duration mockLatency;
  final Duration requestTimeout;
  final http.Client _httpClient;
  String? jwtToken;

  Uri buildUri(String endpointPath, [Map<String, String>? queryParameters]) {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = endpointPath.startsWith('/')
        ? endpointPath
        : '/$endpointPath';
    final uri = Uri.parse('$normalizedBase$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Map<String, String> buildHeaders({bool isJsonBody = false}) {
    return <String, String>{
      HttpHeaders.acceptHeader: 'application/json',
      if (isJsonBody)
        HttpHeaders.contentTypeHeader: 'application/json; charset=UTF-8',
      if (jwtToken != null && jwtToken!.isNotEmpty)
        HttpHeaders.authorizationHeader: 'Bearer $jwtToken',
    };
  }

  Future<http.Response> get(
    String endpointPath, {
    Map<String, String>? queryParameters,
  }) async {
    try {
      return await _httpClient
          .get(buildUri(endpointPath, queryParameters), headers: buildHeaders())
          .timeout(requestTimeout);
    } on TimeoutException catch (e) {
      throw ApiException(
        'Серверден жооп кечикүүдө. Интернет байланышын текшериңиз.',
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException(
        'Серверге туташуу мүмкүн болгон жок. Тармакты же демо режимди текшериңиз.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        'Тармактык сурам аткарылган жок: ${e.message}',
        cause: e,
      );
    }
  }

  Future<http.Response> postJson(
    String endpointPath, {
    required Map<String, dynamic> body,
  }) async {
    try {
      return await _httpClient
          .post(
            buildUri(endpointPath),
            headers: buildHeaders(isJsonBody: true),
            body: jsonEncode(body),
          )
          .timeout(requestTimeout);
    } on TimeoutException catch (e) {
      throw ApiException(
        'Серверден жооп кечикүүдө. Кайра аракет кылып көрүңүз.',
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException('Серверге туташуу мүмкүн болгон жок.', cause: e);
    } on http.ClientException catch (e) {
      throw ApiException('Тармактык ката кетти: ${e.message}', cause: e);
    }
  }

  Future<http.Response> sendMultipart(http.MultipartRequest request) async {
    try {
      request.headers.addAll(buildHeaders());
      final streamed = await _httpClient.send(request).timeout(requestTimeout);
      return await http.Response.fromStream(streamed);
    } on TimeoutException catch (e) {
      throw ApiException(
        'Аудио жүктөө убактысы өтүп кетти. Интернетти текшериңиз.',
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException(
        'Аудио жөнөтүүдө серверге туташуу мүмкүн болгон жок.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        'Аудио файлды жөнөтүүдө ката кетти: ${e.message}',
        cause: e,
      );
    }
  }

  void dispose() {
    _httpClient.close();
  }
}

/// REST API + Seamless Offline/Mock Service for "ҮН КОШ".
class ApiService {
  ApiService({ApiClient? client}) : client = client ?? ApiClient();

  final ApiClient client;

  /// In-memory store backing mock/demo mode so uploaded `.wav` recordings persist
  /// across screens during an offline demo session.
  final List<RecordedSubmission> _mockSubmissions = List<RecordedSubmission>.of(
    KyrgyzPhrasesData.initialSubmissions,
  );

  bool get useMockMode => client.useMockMode;
  set useMockMode(bool value) => client.useMockMode = value;

  String get baseUrl => client.baseUrl;
  set baseUrl(String value) => client.baseUrl = value;

  Future<void> _simulateMockDelay() async {
    if (client.mockLatency > Duration.zero) {
      await Future<void>.delayed(client.mockLatency);
    }
  }

  /// 1. Employee login returning JWT token & employee profile.
  Future<EmployeeAuthSession> loginEmployee(
    String identifier,
    String code,
  ) async {
    if (identifier.trim().isEmpty || code.trim().isEmpty) {
      throw const ApiException(
        'Кызматкердин логини жана коду бош болбошу керек.',
      );
    }

    if (client.useMockMode) {
      await _simulateMockDelay();
      final token =
          'mock_jwt_mbank_${identifier.trim()}_${DateTime.now().millisecondsSinceEpoch}';
      client.jwtToken = token;
      return EmployeeAuthSession(
        jwtToken: token,
        profile: const EmployeeProfile(
          id: 'emp_1042',
          fullName: 'Нургуль Чоюбекова',
          displayName: 'Нургул Асанова',
          department: 'MBANK Кызматкери • Маалыматтарды анализдөө бөлүмү',
          region: 'Борбордук',
          gender: 'female',
          ageGroup: '25-34',
          approvedPoints: 1420,
          pendingPoints: 45,
        ),
      );
    }

    final response = await client.postJson(
      '/auth/login',
      body: {'identifier': identifier.trim(), 'code': code.trim()},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      final session = EmployeeAuthSession.fromJson(jsonMap);
      client.jwtToken = session.jwtToken;
      return session;
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback: 'Кирүү мүмкүн болгон жок (Код: ${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  /// 2. Fetch Kyrgyz STT or TTS prompts (`category`: `'stt'` or `'tts'`).
  Future<List<VoicePhrase>> fetchPrompts({required String category}) async {
    final normalizedCategory = VoiceTaskCategory.fromApiValue(category);

    if (client.useMockMode) {
      await _simulateMockDelay();
      return List<VoicePhrase>.unmodifiable(
        KyrgyzPhrasesData.phrasesFor(normalizedCategory),
      );
    }

    final response = await client.get(
      '/prompts',
      queryParameters: {'category': normalizedCategory.apiValue},
    );

    if (response.statusCode == 200) {
      return compute(_parsePromptsJson, response.body);
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback:
            'Тапшырмаларды жүктөө мүмкүн болгон жок (${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  /// 3. Upload 16kHz Mono `.wav` recording with speaker & device metadata
  /// (`gender`, `ageGroup`, `region`, `deviceInfo`) via `multipart/form-data`.
  Future<RecordedSubmission> uploadRecording({
    required File wavFile,
    required String promptId,
    required String category,
    required double durationSec,
    required Map<String, String> metadata,
  }) async {
    final taskCategory = VoiceTaskCategory.fromApiValue(category);
    if (!wavFile.existsSync()) {
      throw const ApiException(
        'Жаздырылган WAV аудио файлы табылган жок. Кайра жаздырып көрүңүз.',
      );
    }

    final gender = metadata['gender'] ?? 'unspecified';
    final ageGroup = metadata['ageGroup'] ?? metadata['age_group'] ?? '25-34';
    final region = metadata['region'] ?? 'Борбордук';
    final deviceInfo =
        metadata['deviceInfo'] ??
        metadata['device_info'] ??
        _defaultDeviceInfo();
    final promptText = _resolvePromptText(
      promptId: promptId,
      category: taskCategory,
      providedText: metadata['promptText'],
    );

    final normalizedMeta = <String, String>{
      'gender': gender,
      'ageGroup': ageGroup,
      'region': region,
      'deviceInfo': deviceInfo,
    };

    if (client.useMockMode) {
      await _simulateMockDelay();
      final now = DateTime.now();
      final day = now.day.toString().padLeft(2, '0');
      final month = now.month.toString().padLeft(2, '0');
      final dateLabel = '$day.$month.${now.year}';

      final submission = RecordedSubmission(
        id: 'rec_${now.microsecondsSinceEpoch}',
        phraseId: promptId,
        category: taskCategory,
        text: promptText,
        dateLabel: dateLabel,
        durationSeconds: durationSec,
        // AGENTS.md rule: newly submitted recordings strictly enter "Текшерилүүдө"
        status: RecordingVerificationStatus.pendingReview,
        points: taskCategory.pointsPerItem,
        waveformHeights: const [12, 18, 16, 20, 14, 18, 12, 16, 10, 12],
        localAudioPath: wavFile.path,
        metadata: normalizedMeta,
      );
      _mockSubmissions.insert(0, submission);
      return submission;
    }

    final uri = client.buildUri('/recordings');
    final request = http.MultipartRequest('POST', uri)
      ..fields['prompt_id'] = promptId
      ..fields['category'] = taskCategory.apiValue
      ..fields['duration_sec'] = durationSec.toStringAsFixed(2)
      ..fields['gender'] = gender
      ..fields['age_group'] = ageGroup
      ..fields['region'] = region
      ..fields['device_info'] = deviceInfo
      ..fields['prompt_text'] = promptText;

    final filename = p.basename(wavFile.path);
    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        wavFile.path,
        filename: filename.isEmpty ? 'recording_16k.wav' : filename,
        contentType: http.MediaType('audio', 'wav'),
      ),
    );

    final response = await client.sendMultipart(request);
    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      final created = RecordedSubmission.fromJson(jsonMap)
          .copyWith(localAudioPath: wavFile.path, metadata: normalizedMeta);
      _mockSubmissions.insert(0, created);
      return created;
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback:
            'Аудиону серверге жүктөө мүмкүн болгон жок (${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  /// 4. Fetch current user's submitted voice recordings ("Менин жаздырууларым").
  Future<List<RecordedSubmission>> fetchMyRecordings() async {
    if (client.useMockMode) {
      await _simulateMockDelay();
      return List<RecordedSubmission>.unmodifiable(_mockSubmissions);
    }

    final response = await client.get('/recordings');
    if (response.statusCode == 200) {
      final remoteItems = await compute(_parseRecordingsJson, response.body);
      // Merge localAudioPath if the recording was uploaded in this local session
      final localById = {
        for (final item in _mockSubmissions)
          if (item.hasLocalAudio) item.id: item,
      };
      return remoteItems.map((remote) {
        final localMatch = localById[remote.id];
        if (localMatch != null) {
          return remote.copyWith(
            localAudioPath: localMatch.localAudioPath,
            waveformHeights: localMatch.waveformHeights,
          );
        }
        return remote;
      }).toList();
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback:
            'Жаздыруулар тизмесин жүктөө мүмкүн болгон жок (${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  /// 5. Fetch leaderboard rankings for `period` (`'weekly'`, `'monthly'`, `'departments'`).
  Future<List<LeaderboardEntry>> fetchLeaderboard(String period) async {
    final normalizedPeriod = _normalizePeriod(period);

    if (client.useMockMode) {
      await _simulateMockDelay();
      return List<LeaderboardEntry>.unmodifiable(switch (normalizedPeriod) {
        'monthly' => KyrgyzPhrasesData.monthlyLeaderboard,
        'departments' => KyrgyzPhrasesData.departmentLeaderboard,
        _ => KyrgyzPhrasesData.weeklyLeaderboard,
      });
    }

    final response = await client.get(
      '/leaderboard',
      queryParameters: {'period': normalizedPeriod},
    );

    if (response.statusCode == 200) {
      return compute(_parseLeaderboardJson, response.body);
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback:
            'Рейтинг маалыматын жүктөө мүмкүн болгон жок (${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  /// Updates waveform bars on the most recently created mock/cached submission.
  void attachLocalWaveform(String submissionId, List<double> compactBars) {
    final idx = _mockSubmissions.indexWhere((s) => s.id == submissionId);
    if (idx >= 0) {
      _mockSubmissions[idx] = _mockSubmissions[idx].copyWith(
        waveformHeights: compactBars,
      );
    }
  }

  static String _normalizePeriod(String period) {
    return switch (period.trim().toLowerCase()) {
      'monthly' || 'айлык' => 'monthly',
      'departments' || 'бөлүмдөр' => 'departments',
      _ => 'weekly',
    };
  }

  static String _resolvePromptText({
    required String promptId,
    required VoiceTaskCategory category,
    String? providedText,
  }) {
    if (providedText != null && providedText.trim().isNotEmpty) {
      return providedText.trim();
    }
    final all = KyrgyzPhrasesData.phrasesFor(category);
    for (final p in all) {
      if (p.id == promptId) return p.text;
    }
    return 'Кыргызча үн жазуусу';
  }

  static String _defaultDeviceInfo() {
    if (kIsWeb) return 'Flutter Web';
    return '${Platform.operatingSystem} (${Platform.operatingSystemVersion})';
  }

  static String _extractErrorMessage(
    http.Response response, {
    required String fallback,
  }) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'] ?? decoded['message'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
      }
    } catch (_) {
      // Fall back to default Kyrgyz error string.
    }
    return fallback;
  }
}
