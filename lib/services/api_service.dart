import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../data/kyrgyz_phrases_data.dart';
import '../models/voice_models.dart';

// Top-level background isolate parsers matching `un_kosh_backend` Pydantic schemas
List<VoicePhrase> _parsePromptsJson(String responseBody) {
  final decoded = jsonDecode(responseBody);
  final rawList = switch (decoded) {
    final List<dynamic> list => list,
    {'items': final List<dynamic> items} => items,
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
    final List<dynamic> list => list,
    {'items': final List<dynamic> items} => items,
    _ => const <dynamic>[],
  };
  return rawList
      .whereType<Map<String, dynamic>>()
      .map(RecordedSubmission.fromJson)
      .toList();
}

class _LeaderboardParseArgs {
  const _LeaderboardParseArgs(this.responseBody, this.period);
  final String responseBody;
  final String period;
}

List<LeaderboardEntry> _parseLeaderboardJson(_LeaderboardParseArgs args) {
  final decoded = jsonDecode(args.responseBody);
  if (decoded is Map<String, dynamic>) {
    if (args.period == 'departments' &&
        decoded['departments'] is List<dynamic>) {
      return (decoded['departments'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntry.fromDepartmentJson)
          .toList();
    }
    if (decoded['users'] is List<dynamic>) {
      return (decoded['users'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntry.fromUserJson)
          .toList();
    }
    if (decoded['items'] is List<dynamic>) {
      return (decoded['items'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(LeaderboardEntry.fromUserJson)
          .toList();
    }
  }
  if (decoded is List<dynamic>) {
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(LeaderboardEntry.fromUserJson)
        .toList();
  }
  return const <LeaderboardEntry>[];
}

/// Centralized HTTP client configured directly for the local `un_kosh_backend`
/// FastAPI server (`http://127.0.0.1:8000/api/v1`, or `http://10.0.2.2:8000/api/v1` on Android).
class ApiClient {
  ApiClient({
    String? baseUrl,
    this.useMockMode = false,
    this.mockLatency = const Duration(milliseconds: 80),
    this.requestTimeout = const Duration(seconds: 15),
    http.Client? httpClient,
    this.jwtToken,
  }) : baseUrl = baseUrl ?? resolveDefaultBaseUrl(),
       _httpClient = httpClient ?? http.Client();

  static const String defaultLocalFastApiBaseUrl =
      'http://127.0.0.1:8000/api/v1';
  static const String androidEmulatorFastApiBaseUrl =
      'http://10.0.2.2:8000/api/v1';
  static const String defaultProductionBaseUrl =
      'https://api.unkosh.mbank.kg/api/v1';

  /// Automatically selects `10.0.2.2` on Android and `127.0.0.1` on iOS/macOS/Web.
  static String resolveDefaultBaseUrl() {
    if (!kIsWeb && Platform.isAndroid) {
      return androidEmulatorFastApiBaseUrl;
    }
    return defaultLocalFastApiBaseUrl;
  }

  String baseUrl;
  bool useMockMode;
  Duration mockLatency;
  final Duration requestTimeout;
  final http.Client _httpClient;
  String? jwtToken;

  String get _unreachableMessage =>
      'Локалдык FastAPI серверге ($baseUrl) туташуу мүмкүн болгон жок. '
      'Сервер иштеп жатканын текшериңиз же Профиль бөлүмүнөн демо режимди күйгүзүңүз.';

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
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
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
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    }
  }

  Future<http.Response> sendMultipart(http.MultipartRequest request) async {
    try {
      request.headers.addAll(buildHeaders());
      final streamed = await _httpClient.send(request).timeout(requestTimeout);
      return await http.Response.fromStream(streamed);
    } on TimeoutException catch (e) {
      throw ApiException(
        'Аудио жөнөтүүдө сервер жооп берген жок. Локалдык серверди текшериңиз.',
        isConnectionError: true,
        cause: e,
      );
    } on SocketException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw ApiException(
        _unreachableMessage,
        isConnectionError: true,
        cause: e,
      );
    }
  }

  void dispose() {
    _httpClient.close();
  }
}

/// REST API Service aligned with `un_kosh_backend` (`PromptOut`, `RecordingOut`, `LeaderboardResponse`).
class ApiService {
  ApiService({ApiClient? client}) : client = client ?? ApiClient();

  final ApiClient client;

  final List<RecordedSubmission> _sessionSubmissions =
      List<RecordedSubmission>.of(KyrgyzPhrasesData.initialSubmissions);

  /// Local `.wav` path cache keyed by recording ID so newly uploaded recordings
  /// play instantly from local storage while also keeping `audio_url`.
  final Map<String, RecordedSubmission> _uploadedInSessionById = {};

  bool get useMockMode => client.useMockMode;
  set useMockMode(bool value) => client.useMockMode = value;

  String get baseUrl => client.baseUrl;
  set baseUrl(String value) => client.baseUrl = value;

  Future<void> _simulateMockDelay() async {
    if (client.mockLatency > Duration.zero) {
      await Future<void>.delayed(client.mockLatency);
    }
  }

  /// Health check against `GET /api/v1/health`.
  Future<bool> checkHealth() async {
    if (client.useMockMode) return true;
    final response = await client.get('/health');
    return response.statusCode == 200;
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
      return _buildLocalEmployeeSession(identifier.trim());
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

    // If running against `un_kosh_backend` where contributor upsert happens on `/recordings`,
    // gracefully return a local employee profile on 404.
    if (response.statusCode == 404) {
      return _buildLocalEmployeeSession(identifier.trim());
    }

    throw ApiException(
      _extractErrorMessage(
        response,
        fallback: 'Кирүү мүмкүн болгон жок (Код: ${response.statusCode}).',
      ),
      statusCode: response.statusCode,
    );
  }

  EmployeeAuthSession _buildLocalEmployeeSession(String identifier) {
    final token =
        'jwt_mbank_${identifier}_${DateTime.now().millisecondsSinceEpoch}';
    client.jwtToken = token;
    return EmployeeAuthSession(
      jwtToken: token,
      profile: const EmployeeProfile(
        id: '1',
        fullName: 'Нургуль Чоюбекова',
        displayName: 'Нургул Асанова',
        department: 'Маалыматтарды анализдөө бөлүмү',
        region: 'Бишкек',
      ),
    );
  }

  /// 2. Fetch Kyrgyz STT or TTS prompts from `GET /api/v1/prompts?category=STT|TTS`.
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
      final parsed = response.body.length > 32768
          ? await compute(_parsePromptsJson, response.body)
          : _parsePromptsJson(response.body);
      if (parsed.isEmpty && normalizedCategory == VoiceTaskCategory.interview) {
        return List<VoicePhrase>.unmodifiable(
          KyrgyzPhrasesData.interviewPhrases,
        );
      }
      return parsed;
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

  /// 3. Upload 16kHz Mono `.wav` recording via `POST /api/v1/recordings` (`multipart/form-data`)
  /// using exact FastAPI fields: `file`, `prompt_id`, `category`, `prompt_text`,
  /// `user_name`, `department`, `region`.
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

    final userName =
        metadata['user_name'] ?? metadata['userName'] ?? 'Нургуль Чоюбекова';
    final department =
        metadata['department'] ?? 'Маалыматтарды анализдөө бөлүмү';
    final region = metadata['region'] ?? 'Бишкек';
    final gender = metadata['gender'] ?? 'female';
    final ageGroup = metadata['ageGroup'] ?? metadata['age_group'] ?? '25-34';
    final deviceInfo =
        metadata['deviceInfo'] ??
        metadata['device_info'] ??
        _defaultDeviceInfo();
    final rawSpeakerAge =
        (metadata['speaker_age_group'] ?? metadata['speakerAgeGroup'])?.trim();
    final speakerAgeGroup = (rawSpeakerAge != null && rawSpeakerAge.isNotEmpty)
        ? rawSpeakerAge
        : null;
    final rawSpeakerRegion =
        (metadata['speaker_region'] ?? metadata['speakerRegion'])?.trim();
    final speakerRegion =
        (rawSpeakerRegion != null && rawSpeakerRegion.isNotEmpty)
        ? rawSpeakerRegion
        : null;
    final rawSummary =
        (metadata['transcript_summary'] ?? metadata['transcriptSummary'])
            ?.trim();
    final transcriptSummary = (rawSummary != null && rawSummary.isNotEmpty)
        ? rawSummary
        : null;
    final promptText = _resolvePromptText(
      promptId: promptId,
      category: taskCategory,
      providedText: metadata['prompt_text'] ?? metadata['promptText'],
    );

    final normalizedMeta = <String, String>{
      'user_name': userName,
      'department': department,
      'region': region,
      'gender': gender,
      'ageGroup': ageGroup,
      'deviceInfo': deviceInfo,
      'speaker_age_group': ?speakerAgeGroup,
      'speaker_region': ?speakerRegion,
      'transcript_summary': ?transcriptSummary,
    };

    if (client.useMockMode) {
      await _simulateMockDelay();
      final now = DateTime.now();
      final day = now.day.toString().padLeft(2, '0');
      final month = now.month.toString().padLeft(2, '0');
      final dateLabel = '$day.$month.${now.year}';

      final submission = RecordedSubmission(
        id: '${now.microsecondsSinceEpoch}',
        promptId: promptId,
        category: taskCategory,
        promptText: promptText,
        dateLabel: dateLabel,
        durationSec: durationSec,
        status: RecordingVerificationStatus.pendingReview,
        points: taskCategory.pointsPerItem,
        waveformHeights: const [12, 18, 16, 20, 14, 18, 12, 16, 10, 12],
        localAudioPath: wavFile.path,
        userName: userName,
        department: department,
        region: region,
        speakerAgeGroup: speakerAgeGroup,
        speakerRegion: speakerRegion,
        transcriptSummary: transcriptSummary,
        metadata: normalizedMeta,
      );
      _sessionSubmissions.insert(0, submission);
      _uploadedInSessionById[submission.id] = submission;
      return submission;
    }

    final uri = client.buildUri('/recordings');
    final request = http.MultipartRequest('POST', uri)
      ..fields['category'] = taskCategory.apiValue
      ..fields['prompt_text'] = promptText
      ..fields['user_name'] = userName
      ..fields['department'] = department
      ..fields['region'] = region
      ..fields['duration_sec'] = durationSec.toStringAsFixed(3)
      ..fields['gender'] = gender
      ..fields['age_group'] = ageGroup
      ..fields['device_info'] = deviceInfo;

    if (speakerAgeGroup != null) {
      request.fields['speaker_age_group'] = speakerAgeGroup;
    }
    if (speakerRegion != null) {
      request.fields['speaker_region'] = speakerRegion;
    }
    if (transcriptSummary != null) {
      request.fields['transcript_summary'] = transcriptSummary;
    }

    // `un_kosh_backend` validates `int(prompt_id)` when `prompt_id` is non-empty
    final parsedIntPromptId =
        int.tryParse(promptId.trim()) ??
        int.tryParse(promptId.replaceAll(RegExp(r'[^0-9]'), ''));
    if (parsedIntPromptId != null) {
      request.fields['prompt_id'] = parsedIntPromptId.toString();
    }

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
      final parsed = RecordedSubmission.fromJson(jsonMap);
      final normalizedUrl = _rewriteLoopbackUrlIfNeeded(parsed.audioUrl);
      final created = parsed.copyWith(
        localAudioPath: wavFile.path,
        audioUrl: normalizedUrl,
        metadata: normalizedMeta,
      );
      _sessionSubmissions.insert(0, created);
      _uploadedInSessionById[created.id] = created;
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

  /// 4. Fetch recordings from `GET /api/v1/recordings` (`RecordingOut` list).
  Future<List<RecordedSubmission>> fetchMyRecordings({
    String? userName,
    String? status,
  }) async {
    if (client.useMockMode) {
      await _simulateMockDelay();
      return List<RecordedSubmission>.unmodifiable(_sessionSubmissions);
    }

    final query = <String, String>{
      if (userName != null && userName.trim().isNotEmpty)
        'user_name': userName.trim(),
      if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
    };

    final response = await client.get(
      '/recordings',
      queryParameters: query.isEmpty ? null : query,
    );

    if (response.statusCode == 200) {
      final remoteItems = response.body.length > 32768
          ? await compute(_parseRecordingsJson, response.body)
          : _parseRecordingsJson(response.body);
      return remoteItems.map((remote) {
        final localMatch = _uploadedInSessionById[remote.id];
        final resolvedUrl = _rewriteLoopbackUrlIfNeeded(remote.audioUrl);
        return remote.copyWith(
          audioUrl: resolvedUrl,
          localAudioPath: localMatch?.localAudioPath,
          waveformHeights: localMatch?.waveformHeights,
        );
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

  /// 5. Fetch leaderboard from `GET /api/v1/leaderboard` (`LeaderboardResponse`).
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
      final args = _LeaderboardParseArgs(response.body, normalizedPeriod);
      return response.body.length > 32768
          ? compute(_parseLeaderboardJson, args)
          : _parseLeaderboardJson(args);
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

  void attachLocalWaveform(String submissionId, List<double> compactBars) {
    final existing = _uploadedInSessionById[submissionId];
    if (existing != null) {
      _uploadedInSessionById[submissionId] = existing.copyWith(
        waveformHeights: compactBars,
      );
    }
    final idx = _sessionSubmissions.indexWhere((s) => s.id == submissionId);
    if (idx >= 0) {
      _sessionSubmissions[idx] = _sessionSubmissions[idx].copyWith(
        waveformHeights: compactBars,
      );
    }
  }

  /// Ensures `http://127.0.0.1:8000/...` audio URLs work on Android Emulator (`10.0.2.2`).
  String? _rewriteLoopbackUrlIfNeeded(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return rawUrl;
    if (!kIsWeb &&
        Platform.isAndroid &&
        client.baseUrl.contains('10.0.2.2') &&
        rawUrl.contains('127.0.0.1')) {
      return rawUrl.replaceFirst('127.0.0.1', '10.0.2.2');
    }
    return rawUrl;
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
