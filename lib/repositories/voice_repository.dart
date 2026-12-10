import 'dart:io';

import '../models/voice_models.dart';
import '../services/api_service.dart';

/// Repository layer isolating data access, caching, and metadata enrichment
/// between UI screens and [ApiService] (`un_kosh_backend`).
class VoiceRepository {
  VoiceRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  ApiService get apiService => _apiService;

  final Map<VoiceTaskCategory, List<VoicePhrase>> _promptCache = {};
  EmployeeAuthSession? _session;

  EmployeeAuthSession? get currentSession => _session;

  bool get isMockMode => _apiService.useMockMode;

  void configureBackend({required bool useMockMode, String? baseUrl}) {
    _apiService.useMockMode = useMockMode;
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      _apiService.baseUrl = baseUrl.trim();
    }
    _promptCache.clear();
  }

  Future<EmployeeAuthSession> signInEmployee({
    required String identifier,
    required String code,
  }) async {
    final session = await _apiService.loginEmployee(identifier, code);
    _session = session;
    return session;
  }

  Future<List<VoicePhrase>> getPrompts(
    VoiceTaskCategory category, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _promptCache.containsKey(category)) {
      return _promptCache[category]!;
    }
    final prompts = await _apiService.fetchPrompts(category: category.apiValue);
    _promptCache[category] = prompts;
    return prompts;
  }

  Future<RecordedSubmission> submitRecording({
    required File wavFile,
    required VoicePhrase phrase,
    required double durationSec,
    required List<double> compactWaveformHeights,
    required String region,
    String userName = 'Нургуль Чоюбекова',
    String department = 'Маалыматтарды анализдөө бөлүмү',
    String gender = 'female',
    String ageGroup = '25-34',
    String? deviceInfo,
    String? speakerAgeGroup,
    String? speakerRegion,
    String? transcriptSummary,
  }) async {
    final created = await _apiService.uploadRecording(
      wavFile: wavFile,
      promptId: phrase.id,
      category: phrase.category.apiValue,
      durationSec: durationSec,
      metadata: <String, String>{
        'user_name': userName,
        'department': department,
        'region': region,
        'prompt_text': phrase.text,
        'gender': gender,
        'ageGroup': ageGroup,
        'deviceInfo': ?deviceInfo,
        if (speakerAgeGroup != null && speakerAgeGroup.trim().isNotEmpty)
          'speaker_age_group': speakerAgeGroup.trim(),
        if (speakerRegion != null && speakerRegion.trim().isNotEmpty)
          'speaker_region': speakerRegion.trim(),
        if (transcriptSummary != null && transcriptSummary.trim().isNotEmpty)
          'transcript_summary': transcriptSummary.trim(),
      },
    );

    final withWaveform = created.copyWith(
      waveformHeights: compactWaveformHeights,
    );
    _apiService.attachLocalWaveform(created.id, compactWaveformHeights);
    return withWaveform;
  }

  Future<List<RecordedSubmission>> getMyRecordings({
    String? userName,
    String? status,
  }) {
    return _apiService.fetchMyRecordings(userName: userName, status: status);
  }

  Future<List<LeaderboardEntry>> getLeaderboard(String period) {
    return _apiService.fetchLeaderboard(period);
  }
}
