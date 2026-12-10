import 'package:material_ui/material_ui.dart';

/// Domain exception carrying a natural Kyrgyz user-facing message.
class ApiException implements Exception {
  const ApiException(
    this.messageKy, {
    this.statusCode,
    this.isConnectionError = false,
    this.cause,
  });

  final String messageKy;
  final int? statusCode;
  final bool isConnectionError;
  final Object? cause;

  @override
  String toString() => messageKy;
}

/// Saved contributor onboarding profile & consent state.
class ContributorProfileConfig {
  const ContributorProfileConfig({
    required this.fullName,
    required this.department,
    required this.dialectLabel,
    required this.regionCode,
    this.consentAccepted = true,
  });

  final String fullName;
  final String department;
  final String dialectLabel;
  final String regionCode;
  final bool consentAccepted;

  String get displayName => fullName.trim();

  factory ContributorProfileConfig.fromJson(Map<String, dynamic> json) {
    final fullName = (json['full_name'] ?? '').toString().trim();
    final dialect = (json['dialect_label'] ?? 'Борбордук (Бишкек, Чүй)')
        .toString();
    return ContributorProfileConfig(
      fullName: fullName,
      department: (json['department'] ?? 'Маалыматтарды анализдөө бөлүмү')
          .toString(),
      dialectLabel: dialect,
      regionCode: (json['region_code'] ?? dialect.split(' ').first).toString(),
      consentAccepted: json['consent_accepted'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'full_name': fullName.trim(),
    'department': department,
    'dialect_label': dialectLabel,
    'region_code': regionCode,
    'consent_accepted': consentAccepted,
  };
}

/// Authenticated MBANK employee profile.
class EmployeeProfile {
  const EmployeeProfile({
    required this.id,
    required this.fullName,
    required this.displayName,
    required this.department,
    required this.region,
    this.gender = 'female',
    this.ageGroup = '25-34',
    this.approvedPoints = 1420,
    this.pendingPoints = 45,
  });

  final String id;
  final String fullName;
  final String displayName;
  final String department;
  final String region;
  final String gender;
  final String ageGroup;
  final int approvedPoints;
  final int pendingPoints;

  factory EmployeeProfile.fromJson(Map<String, dynamic> json) {
    final userName =
        (json['user_name'] ??
                json['full_name'] ??
                json['fullName'] ??
                'Нургуль Чоюбекова')
            .toString();
    return EmployeeProfile(
      id: (json['id'] ?? '1').toString(),
      fullName: userName,
      displayName: (json['display_name'] ?? userName).toString(),
      department: (json['department'] ?? 'Маалыматтарды анализдөө бөлүмү')
          .toString(),
      region: (json['region'] ?? 'Бишкек').toString(),
      gender: (json['gender'] ?? 'female').toString(),
      ageGroup: (json['age_group'] ?? json['ageGroup'] ?? '25-34').toString(),
      approvedPoints:
          (json['points'] as num?)?.toInt() ??
          (json['approved_points'] as num?)?.toInt() ??
          0,
      pendingPoints: (json['pending_points'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_name': fullName,
    'display_name': displayName,
    'department': department,
    'region': region,
    'gender': gender,
    'age_group': ageGroup,
    'approved_points': approvedPoints,
    'pending_points': pendingPoints,
  };
}

/// JWT authentication session returned by `loginEmployee`.
class EmployeeAuthSession {
  const EmployeeAuthSession({required this.jwtToken, required this.profile});

  final String jwtToken;
  final EmployeeProfile profile;

  factory EmployeeAuthSession.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    final userMap = rawUser is Map<String, dynamic> ? rawUser : json;
    return EmployeeAuthSession(
      jwtToken: (json['access_token'] ?? json['token'] ?? '').toString(),
      profile: EmployeeProfile.fromJson(userMap),
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': jwtToken,
    'token_type': 'Bearer',
    'user': profile.toJson(),
  };
}

/// Voice AI dataset task categories: Speech-to-Text (`STT`), Text-to-Speech (`TTS`),
/// and Oral Heritage Elder Interviews (`INTERVIEW` — «Чоң энемден интервью • Мурас»).
enum VoiceTaskCategory {
  stt,
  tts,
  interview;

  static VoiceTaskCategory fromApiValue(String raw) {
    return switch (raw.trim().toUpperCase()) {
      'TTS' => VoiceTaskCategory.tts,
      'INTERVIEW' || 'МУРАС' => VoiceTaskCategory.interview,
      _ => VoiceTaskCategory.stt,
    };
  }

  /// Uppercase category code expected by `un_kosh_backend` (`"STT"`, `"TTS"`, or `"INTERVIEW"`).
  String get apiValue => switch (this) {
    VoiceTaskCategory.stt => 'STT',
    VoiceTaskCategory.tts => 'TTS',
    VoiceTaskCategory.interview => 'INTERVIEW',
  };

  String get title => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фразалар (STT)',
    VoiceTaskCategory.tts => 'Текстти окуу (TTS)',
    VoiceTaskCategory.interview => 'Мурас (Интервью)',
  };

  String get studioBadgeLabel => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фразалар · STT',
    VoiceTaskCategory.tts => 'Текстти окуу · TTS',
    VoiceTaskCategory.interview => 'Чоң энемден интервью · Мурас',
  };

  String get historyBadgeLabel => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фраза (STT)',
    VoiceTaskCategory.tts => 'Текст окуу (TTS)',
    VoiceTaskCategory.interview => 'Мурас (Интервью)',
  };

  String get shortCode => switch (this) {
    VoiceTaskCategory.stt => 'STT',
    VoiceTaskCategory.tts => 'TTS',
    VoiceTaskCategory.interview => 'МУРАС',
  };

  String get subtitle => switch (this) {
    VoiceTaskCategory.stt => 'Үн буйруктары жана күнүмдүк сүйлөмдөр',
    VoiceTaskCategory.tts => 'AI үнү үчүн көркөм окуу тексттери',
    VoiceTaskCategory.interview =>
      'Улуу муундун үнүн жана тарыхын санарип архивге сактоо',
  };

  /// Pending points awarded per submitted recording (+10 STT, +20 TTS, +50 INTERVIEW).
  int get pointsPerItem => switch (this) {
    VoiceTaskCategory.stt => 10,
    VoiceTaskCategory.tts => 20,
    VoiceTaskCategory.interview => 50,
  };

  String get rewardSummary => switch (this) {
    VoiceTaskCategory.stt => '+10 упай · 10 сүйлөм',
    VoiceTaskCategory.tts => '+20 упай · 10 сүйлөм',
    VoiceTaskCategory.interview => '+50 упай · 7 суроо',
  };

  IconData get icon => switch (this) {
    VoiceTaskCategory.stt => Icons.mic_rounded,
    VoiceTaskCategory.tts => Icons.menu_book_rounded,
    VoiceTaskCategory.interview => Icons.auto_stories_rounded,
  };
}

/// Phrase / prompt model matching `PromptOut` in `un_kosh_backend/app/schemas.py`.
class VoicePhrase {
  const VoicePhrase({
    required this.id,
    required this.category,
    required this.text,
    required this.topicTag,
    required this.points,
    this.hint,
  });

  final String id;
  final VoiceTaskCategory category;
  final String text;
  final String topicTag;
  final int points;
  final String? hint;

  String get quotedText => '«$text»';

  factory VoicePhrase.fromJson(Map<String, dynamic> json) {
    final category = VoiceTaskCategory.fromApiValue(
      (json['category'] ?? 'STT').toString(),
    );
    final rawDomain = (json['domain'] ?? json['topic_tag'] ?? '').toString();
    final topicTag = switch (rawDomain.trim().toLowerCase()) {
      'banking' => 'Банкинг',
      'daily' => 'Күнүмдүк',
      'heritage' || 'interview' => 'Мурас',
      '' => category == VoiceTaskCategory.interview ? 'Мурас' : 'Банкинг',
      _ => rawDomain,
    };

    return VoicePhrase(
      id: (json['id'] ?? json['prompt_id'] ?? '').toString(),
      category: category,
      text: (json['text'] ?? json['prompt_text'] ?? '').toString(),
      topicTag: topicTag,
      points:
          (json['points_reward'] as num?)?.toInt() ??
          (json['points'] as num?)?.toInt() ??
          category.pointsPerItem,
      hint: json['hint']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': int.tryParse(id) ?? id,
    'category': category.apiValue,
    'text': text,
    'domain': topicTag,
    'hint': hint,
    'points_reward': points,
  };
}

/// Verification status matching `un_kosh_backend` (`pending`, `approved`, `rejected`).
enum RecordingVerificationStatus {
  pendingReview,
  approved,
  needsRerecord;

  static RecordingVerificationStatus fromApiValue(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'approved' || 'кабыл алынды' => RecordingVerificationStatus.approved,
      'rejected' ||
      'needsrerecord' ||
      'needs_rerecord' ||
      'кайра жаздыруу' ||
      'кайра жаздыруу керек' => RecordingVerificationStatus.needsRerecord,
      _ => RecordingVerificationStatus.pendingReview,
    };
  }

  String get apiValue => switch (this) {
    RecordingVerificationStatus.pendingReview => 'pending',
    RecordingVerificationStatus.approved => 'approved',
    RecordingVerificationStatus.needsRerecord => 'rejected',
  };

  String get label => switch (this) {
    RecordingVerificationStatus.pendingReview => 'Текшерилүүдө',
    RecordingVerificationStatus.approved => 'Кабыл алынды',
    RecordingVerificationStatus.needsRerecord => 'Кайра жаздыруу керек',
  };
}

/// User recording entry matching `RecordingOut` in `un_kosh_backend/app/schemas.py`.
class RecordedSubmission {
  const RecordedSubmission({
    required this.id,
    required this.promptId,
    required this.category,
    required this.promptText,
    required this.dateLabel,
    required this.durationSec,
    required this.status,
    required this.points,
    required this.waveformHeights,
    this.audioUrl,
    this.localAudioPath,
    this.userName = 'Нургуль Чоюбекова',
    this.department = 'Маалыматтарды анализдөө бөлүмү',
    this.region = 'Бишкек',
    this.statusLabel,
    this.reviewerNote,
    this.speakerAgeGroup,
    this.speakerRegion,
    this.transcriptSummary,
    this.createdAt,
    this.metadata = const <String, String>{},
  });

  final String id;
  final String promptId;
  final VoiceTaskCategory category;
  final String promptText;
  final String dateLabel;
  final double durationSec;
  final RecordingVerificationStatus status;
  final int points;
  final List<double> waveformHeights;

  /// Full playback URL returned by FastAPI (`audio_url`).
  final String? audioUrl;

  /// Local `.wav` file path recorded on device for immediate offline/local playback.
  final String? localAudioPath;

  final String userName;
  final String department;
  final String region;
  final String? statusLabel;
  final String? reviewerNote;
  final String? speakerAgeGroup;
  final String? speakerRegion;
  final String? transcriptSummary;
  final DateTime? createdAt;
  final Map<String, String> metadata;

  // Backward-compatible getters used across UI screens & widgets
  String get phraseId => promptId;
  String get text => promptText;
  double get durationSeconds => durationSec;

  bool get hasLocalAudio =>
      localAudioPath != null && localAudioPath!.isNotEmpty;

  bool get hasRemoteAudio => audioUrl != null && audioUrl!.isNotEmpty;

  bool get isPlayable => hasLocalAudio || hasRemoteAudio;

  String get quotedText =>
      promptText.startsWith('«') ? promptText : '«$promptText»';

  String get formattedDuration {
    final totalSeconds = durationSec.round().clamp(1, 3599);
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  RecordedSubmission copyWith({
    String? id,
    String? localAudioPath,
    String? audioUrl,
    List<double>? waveformHeights,
    String? reviewerNote,
    Map<String, String>? metadata,
  }) {
    return RecordedSubmission(
      id: id ?? this.id,
      promptId: promptId,
      category: category,
      promptText: promptText,
      dateLabel: dateLabel,
      durationSec: durationSec,
      status: status,
      points: points,
      waveformHeights: waveformHeights ?? this.waveformHeights,
      audioUrl: audioUrl ?? this.audioUrl,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      userName: userName,
      department: department,
      region: region,
      statusLabel: statusLabel,
      reviewerNote: reviewerNote ?? this.reviewerNote,
      speakerAgeGroup: speakerAgeGroup,
      speakerRegion: speakerRegion,
      transcriptSummary: transcriptSummary,
      createdAt: createdAt,
      metadata: metadata ?? this.metadata,
    );
  }

  factory RecordedSubmission.fromJson(Map<String, dynamic> json) {
    final category = VoiceTaskCategory.fromApiValue(
      (json['category'] ?? 'STT').toString(),
    );
    final status = RecordingVerificationStatus.fromApiValue(
      (json['status'] ?? 'pending').toString(),
    );
    final awarded = (json['points_awarded'] as num?)?.toInt() ?? 0;
    final explicitPoints = (json['points'] as num?)?.toInt();
    final resolvedPoints = switch (status) {
      RecordingVerificationStatus.approved =>
        awarded > 0 ? awarded : (explicitPoints ?? category.pointsPerItem),
      _ => explicitPoints ?? category.pointsPerItem,
    };

    final rawWave = json['waveform_heights'] ?? json['waveformHeights'];
    final heights = rawWave is List
        ? rawWave.map((e) => (e as num).toDouble()).toList()
        : const <double>[12, 18, 14, 20, 12, 16, 14, 18, 10, 12];

    final rawCreatedAt = json['created_at']?.toString();
    final parsedCreatedAt = rawCreatedAt != null && rawCreatedAt.isNotEmpty
        ? DateTime.tryParse(rawCreatedAt)?.toLocal()
        : null;
    final dateLabel = _formatCreatedAtDate(
      rawCreatedAt,
      fallback: (json['date_label'] ?? '09.12.2026').toString(),
    );

    final rawNote = json['reviewer_note']?.toString().trim();
    final reviewerNote = (rawNote != null && rawNote.isNotEmpty)
        ? rawNote
        : null;
    final rawSpeakerAge = json['speaker_age_group']?.toString().trim();
    final speakerAgeGroup = (rawSpeakerAge != null && rawSpeakerAge.isNotEmpty)
        ? rawSpeakerAge
        : null;
    final rawSpeakerRegion = json['speaker_region']?.toString().trim();
    final speakerRegion =
        (rawSpeakerRegion != null && rawSpeakerRegion.isNotEmpty)
        ? rawSpeakerRegion
        : null;
    final rawSummary = json['transcript_summary']?.toString().trim();
    final transcriptSummary = (rawSummary != null && rawSummary.isNotEmpty)
        ? rawSummary
        : null;

    final userName = (json['user_name'] ?? 'Нургуль Чоюбекова').toString();
    final department = (json['department'] ?? 'Жалпы').toString();
    final region = (json['region'] ?? 'Бишкек').toString();

    return RecordedSubmission(
      id: (json['id'] ?? '').toString(),
      promptId: (json['prompt_id'] ?? json['phrase_id'] ?? '').toString(),
      category: category,
      promptText: (json['prompt_text'] ?? json['text'] ?? '').toString(),
      dateLabel: dateLabel,
      durationSec:
          ((json['duration_sec'] ?? json['duration_seconds']) as num?)
              ?.toDouble() ??
          0.0,
      status: status,
      statusLabel: json['status_label']?.toString(),
      reviewerNote: reviewerNote,
      speakerAgeGroup: speakerAgeGroup,
      speakerRegion: speakerRegion,
      transcriptSummary: transcriptSummary,
      createdAt: parsedCreatedAt,
      points: resolvedPoints,
      waveformHeights: heights,
      audioUrl: json['audio_url']?.toString(),
      localAudioPath: json['local_audio_path']?.toString(),
      userName: userName,
      department: department,
      region: region,
      metadata: <String, String>{
        'user_name': userName,
        'department': department,
        'region': region,
        'speaker_age_group': ?speakerAgeGroup,
        'speaker_region': ?speakerRegion,
        'transcript_summary': ?transcriptSummary,
      },
    );
  }

  Map<String, dynamic> toJson() => {
    'id': int.tryParse(id) ?? id,
    'prompt_id': int.tryParse(promptId) ?? promptId,
    'category': category.apiValue,
    'prompt_text': promptText,
    'user_name': userName,
    'department': department,
    'region': region,
    'audio_url': audioUrl,
    'duration_sec': durationSec,
    'status': status.apiValue,
    'status_label': statusLabel ?? status.label,
    'reviewer_note': reviewerNote,
    'speaker_age_group': speakerAgeGroup,
    'speaker_region': speakerRegion,
    'transcript_summary': transcriptSummary,
    'points_awarded': status == RecordingVerificationStatus.approved
        ? points
        : 0,
  };

  static String _formatCreatedAtDate(
    String? rawIso, {
    required String fallback,
  }) {
    if (rawIso == null || rawIso.isEmpty) return fallback;
    final parsed = DateTime.tryParse(rawIso)?.toLocal();
    if (parsed == null) return fallback;
    final day = parsed.day.toString().padLeft(2, '0');
    final month = parsed.month.toString().padLeft(2, '0');
    return '$day.$month.${parsed.year}';
  }
}

/// Contributor or Department entry matching `UserLeaderboardEntry` &
/// `DepartmentLeaderboardEntry` in `un_kosh_backend/app/schemas.py`.
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.userName,
    required this.shortName,
    required this.initials,
    required this.recordingsCount,
    required this.points,
    required this.avatarTone,
    this.userId,
    this.department,
    this.region,
    this.approvedRecordings = 0,
    this.pendingRecordings = 0,
    this.totalDurationSec = 0.0,
  });

  final int rank;
  final int? userId;
  final String userName;
  final String shortName;
  final String initials;
  final int recordingsCount;
  final int points;
  final AvatarTone avatarTone;
  final String? department;
  final String? region;
  final int approvedRecordings;
  final int pendingRecordings;
  final double totalDurationSec;

  String get name => userName;

  factory LeaderboardEntry.fromUserJson(Map<String, dynamic> json) {
    final rank = (json['rank'] as num?)?.toInt() ?? 1;
    final fullName = (json['user_name'] ?? json['name'] ?? 'Аноним')
        .toString()
        .trim();
    return LeaderboardEntry(
      rank: rank,
      userId: (json['user_id'] as num?)?.toInt(),
      userName: fullName,
      shortName: (json['short_name'] ?? _abbreviateName(fullName)).toString(),
      initials: (json['initials'] ?? _extractInitials(fullName)).toString(),
      recordingsCount:
          (json['total_recordings'] as num?)?.toInt() ??
          (json['recordings_count'] as num?)?.toInt() ??
          0,
      approvedRecordings: (json['approved_recordings'] as num?)?.toInt() ?? 0,
      pendingRecordings: (json['pending_recordings'] as num?)?.toInt() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toDouble() ?? 0.0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      avatarTone: _toneForRank(rank, json['avatar_tone']?.toString()),
      department: json['department']?.toString(),
      region: json['region']?.toString(),
    );
  }

  factory LeaderboardEntry.fromDepartmentJson(Map<String, dynamic> json) {
    final rank = (json['rank'] as num?)?.toInt() ?? 1;
    final dept = (json['department'] ?? json['name'] ?? 'Жалпы')
        .toString()
        .trim();
    return LeaderboardEntry(
      rank: rank,
      userName: dept,
      shortName: _shortenDepartment(dept),
      initials: _extractInitials(dept),
      recordingsCount:
          (json['total_recordings'] as num?)?.toInt() ??
          (json['recordings_count'] as num?)?.toInt() ??
          0,
      approvedRecordings: (json['approved_recordings'] as num?)?.toInt() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toDouble() ?? 0.0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      avatarTone: _toneForRank(rank, json['avatar_tone']?.toString()),
      department: dept,
    );
  }

  static AvatarTone _toneForRank(int rank, String? explicitTone) {
    if (explicitTone != null) {
      return switch (explicitTone) {
        'gold' => AvatarTone.gold,
        'neutral' => AvatarTone.neutral,
        'vibrant' => AvatarTone.vibrant,
        _ => AvatarTone.emerald,
      };
    }
    return switch (rank) {
      1 || 3 => AvatarTone.gold,
      2 || 4 || 8 => AvatarTone.emerald,
      _ => AvatarTone.neutral,
    };
  }

  static String _abbreviateName(String fullName) {
    final parts = fullName
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length <= 1) return fullName;
    return '${parts.first} ${parts[1].characters.first}.';
  }

  static String _shortenDepartment(String dept) {
    final words = dept
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'Жалпы';
    if (words.first.length <= 12) return words.first;
    return '${words.first.characters.take(10)}…';
  }

  static String _extractInitials(String label) {
    final parts = label
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ҮК';
    if (parts.length == 1) {
      final chars = parts.first.characters.take(2).toString();
      return chars.toUpperCase();
    }
    return '${parts[0].characters.first}${parts[1].characters.first}'
        .toUpperCase();
  }
}

enum AvatarTone { emerald, gold, neutral, vibrant }

/// Platform summary returned inside `/api/v1/leaderboard`.
class PlatformSummaryStats {
  const PlatformSummaryStats({
    this.totalRecordings = 0,
    this.approvedRecordings = 0,
    this.pendingRecordings = 0,
    this.rejectedRecordings = 0,
    this.totalDurationSec = 0.0,
    this.totalContributors = 0,
    this.totalPointsAwarded = 0,
  });

  final int totalRecordings;
  final int approvedRecordings;
  final int pendingRecordings;
  final int rejectedRecordings;
  final double totalDurationSec;
  final int totalContributors;
  final int totalPointsAwarded;

  factory PlatformSummaryStats.fromJson(Map<String, dynamic> json) {
    return PlatformSummaryStats(
      totalRecordings: (json['total_recordings'] as num?)?.toInt() ?? 0,
      approvedRecordings: (json['approved_recordings'] as num?)?.toInt() ?? 0,
      pendingRecordings: (json['pending_recordings'] as num?)?.toInt() ?? 0,
      rejectedRecordings: (json['rejected_recordings'] as num?)?.toInt() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toDouble() ?? 0.0,
      totalContributors: (json['total_contributors'] as num?)?.toInt() ?? 0,
      totalPointsAwarded: (json['total_points_awarded'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Achievement badge shown on "Сыйлыктар".
class AchievementBadgeModel {
  const AchievementBadgeModel({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isUnlocked,
    required this.tone,
    this.progress,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isUnlocked;
  final AvatarTone tone;
  final double? progress;
}

/// Redeemable reward or contest item shown on "Сыйлыктар".
class RewardItemModel {
  const RewardItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.actionLabel,
    required this.icon,
    required this.isPrimaryAction,
    this.pointsCost,
  });

  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final String actionLabel;
  final IconData icon;
  final bool isPrimaryAction;
  final int? pointsCost;
}
