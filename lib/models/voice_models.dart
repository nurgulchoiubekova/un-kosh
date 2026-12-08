import 'package:material_ui/material_ui.dart';

/// Domain exception carrying a natural Kyrgyz user-facing message.
class ApiException implements Exception {
  const ApiException(this.messageKy, {this.statusCode, this.cause});

  final String messageKy;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => messageKy;
}

/// Authenticated MBANK employee profile returned by `loginEmployee`.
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
    return EmployeeProfile(
      id: (json['id'] ?? 'emp_001').toString(),
      fullName: (json['full_name'] ?? json['fullName'] ?? 'Нургуль Чоюбекова')
          .toString(),
      displayName:
          (json['display_name'] ?? json['displayName'] ?? 'Нургул Асанова')
              .toString(),
      department:
          (json['department'] ??
                  'MBANK Кызматкери • Маалыматтарды анализдөө бөлүмү')
              .toString(),
      region: (json['region'] ?? 'Борбордук').toString(),
      gender: (json['gender'] ?? 'female').toString(),
      ageGroup: (json['age_group'] ?? json['ageGroup'] ?? '25-34').toString(),
      approvedPoints: (json['approved_points'] as num?)?.toInt() ?? 1420,
      pendingPoints: (json['pending_points'] as num?)?.toInt() ?? 45,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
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
    final userMap = rawUser is Map<String, dynamic>
        ? rawUser
        : <String, dynamic>{};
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

/// Voice AI dataset task categories: Speech-to-Text (STT) and Text-to-Speech (TTS).
enum VoiceTaskCategory {
  stt,
  tts;

  static VoiceTaskCategory fromApiValue(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'tts' => VoiceTaskCategory.tts,
      _ => VoiceTaskCategory.stt,
    };
  }

  String get apiValue => name;

  String get title => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фразалар (STT)',
    VoiceTaskCategory.tts => 'Текстти окуу (TTS)',
  };

  String get studioBadgeLabel => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фразалар · STT',
    VoiceTaskCategory.tts => 'Текстти окуу · TTS',
  };

  String get historyBadgeLabel => switch (this) {
    VoiceTaskCategory.stt => 'Кыска фраза (STT)',
    VoiceTaskCategory.tts => 'Текст окуу (TTS)',
  };

  String get shortCode => switch (this) {
    VoiceTaskCategory.stt => 'STT',
    VoiceTaskCategory.tts => 'TTS',
  };

  String get subtitle => switch (this) {
    VoiceTaskCategory.stt => 'Үн буйруктары жана күнүмдүк сүйлөмдөр',
    VoiceTaskCategory.tts => 'AI үнү үчүн көркөм окуу тексттери',
  };

  /// Pending points awarded per submitted recording (+10 for STT, +20 for TTS).
  int get pointsPerItem => switch (this) {
    VoiceTaskCategory.stt => 10,
    VoiceTaskCategory.tts => 20,
  };

  String get rewardSummary => switch (this) {
    VoiceTaskCategory.stt => '+10 упай · 10 сүйлөм',
    VoiceTaskCategory.tts => '+20 упай · 5 абзац',
  };

  IconData get icon => switch (this) {
    VoiceTaskCategory.stt => Icons.mic_rounded,
    VoiceTaskCategory.tts => Icons.menu_book_rounded,
  };
}

/// Phrase / paragraph prompt for Kyrgyz banking STT or TTS recording.
class VoicePhrase {
  const VoicePhrase({
    required this.id,
    required this.category,
    required this.text,
    required this.topicTag,
    required this.points,
  });

  final String id;
  final VoiceTaskCategory category;
  final String text;
  final String topicTag;
  final int points;

  String get quotedText => '«$text»';

  factory VoicePhrase.fromJson(Map<String, dynamic> json) {
    final category = VoiceTaskCategory.fromApiValue(
      (json['category'] ?? 'stt').toString(),
    );
    return VoicePhrase(
      id: (json['id'] ?? '').toString(),
      category: category,
      text: (json['text'] ?? '').toString(),
      topicTag: (json['topic_tag'] ?? json['topicTag'] ?? 'Банкинг').toString(),
      points: (json['points'] as num?)?.toInt() ?? category.pointsPerItem,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.apiValue,
    'text': text,
    'topic_tag': topicTag,
    'points': points,
  };
}

/// Verification status of a submitted voice recording.
enum RecordingVerificationStatus {
  pendingReview,
  approved,
  needsRerecord;

  static RecordingVerificationStatus fromApiValue(String raw) {
    return switch (raw.trim()) {
      'approved' || 'Кабыл алынды' => RecordingVerificationStatus.approved,
      'needsRerecord' ||
      'needs_rerecord' ||
      'Кайра жаздыруу керек' => RecordingVerificationStatus.needsRerecord,
      _ => RecordingVerificationStatus.pendingReview,
    };
  }

  String get apiValue => name;

  String get label => switch (this) {
    RecordingVerificationStatus.pendingReview => 'Текшерилүүдө',
    RecordingVerificationStatus.approved => 'Кабыл алынды',
    RecordingVerificationStatus.needsRerecord => 'Кайра жаздыруу керек',
  };
}

/// User recording entry displayed in "Менин жаздырууларым".
class RecordedSubmission {
  const RecordedSubmission({
    required this.id,
    required this.phraseId,
    required this.category,
    required this.text,
    required this.dateLabel,
    required this.durationSeconds,
    required this.status,
    required this.points,
    required this.waveformHeights,
    this.localAudioPath,
    this.remoteAudioUrl,
    this.metadata = const <String, String>{},
  });

  final String id;
  final String phraseId;
  final VoiceTaskCategory category;
  final String text;
  final String dateLabel;
  final double durationSeconds;
  final RecordingVerificationStatus status;
  final int points;
  final List<double> waveformHeights;

  /// Local `.wav` file path recorded via `record` for real `just_audio` playback.
  final String? localAudioPath;
  final String? remoteAudioUrl;
  final Map<String, String> metadata;

  bool get hasLocalAudio =>
      localAudioPath != null && localAudioPath!.isNotEmpty;

  String get quotedText => text.startsWith('«') ? text : '«$text»';

  String get formattedDuration {
    final totalSeconds = durationSeconds.round().clamp(1, 3599);
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  RecordedSubmission copyWith({
    String? id,
    String? localAudioPath,
    String? remoteAudioUrl,
    List<double>? waveformHeights,
    Map<String, String>? metadata,
  }) {
    return RecordedSubmission(
      id: id ?? this.id,
      phraseId: phraseId,
      category: category,
      text: text,
      dateLabel: dateLabel,
      durationSeconds: durationSeconds,
      status: status,
      points: points,
      waveformHeights: waveformHeights ?? this.waveformHeights,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      remoteAudioUrl: remoteAudioUrl ?? this.remoteAudioUrl,
      metadata: metadata ?? this.metadata,
    );
  }

  factory RecordedSubmission.fromJson(Map<String, dynamic> json) {
    final category = VoiceTaskCategory.fromApiValue(
      (json['category'] ?? 'stt').toString(),
    );
    final rawWave = json['waveform_heights'] ?? json['waveformHeights'];
    final heights = rawWave is List
        ? rawWave.map((e) => (e as num).toDouble()).toList()
        : const <double>[12, 18, 14, 20, 12, 16, 14, 18, 10, 12];

    final rawMeta = json['metadata'];
    final parsedMeta = <String, String>{};
    if (rawMeta is Map) {
      for (final entry in rawMeta.entries) {
        parsedMeta[entry.key.toString()] = entry.value.toString();
      }
    }

    return RecordedSubmission(
      id: (json['id'] ?? '').toString(),
      phraseId: (json['phrase_id'] ?? json['prompt_id'] ?? '').toString(),
      category: category,
      text: (json['text'] ?? json['prompt_text'] ?? '').toString(),
      dateLabel: (json['date_label'] ?? json['dateLabel'] ?? '08.12.2026')
          .toString(),
      durationSeconds:
          (json['duration_seconds'] ?? json['duration_sec'] as num?)
              ?.toDouble() ??
          4.0,
      status: RecordingVerificationStatus.fromApiValue(
        (json['status'] ?? 'pendingReview').toString(),
      ),
      points: (json['points'] as num?)?.toInt() ?? category.pointsPerItem,
      waveformHeights: heights,
      localAudioPath: json['local_audio_path']?.toString(),
      remoteAudioUrl: json['audio_url']?.toString(),
      metadata: parsedMeta,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'phrase_id': phraseId,
    'category': category.apiValue,
    'text': text,
    'date_label': dateLabel,
    'duration_seconds': durationSeconds,
    'status': status.apiValue,
    'points': points,
    'waveform_heights': waveformHeights,
    if (localAudioPath != null) 'local_audio_path': localAudioPath,
    if (remoteAudioUrl != null) 'audio_url': remoteAudioUrl,
    'metadata': metadata,
  };
}

/// Contributor entry on the Leaderboard ("Рейтинг").
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.shortName,
    required this.initials,
    required this.recordingsCount,
    required this.points,
    required this.avatarTone,
    this.department,
  });

  final int rank;
  final String name;
  final String shortName;
  final String initials;
  final int recordingsCount;
  final int points;
  final AvatarTone avatarTone;
  final String? department;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    final toneStr = (json['avatar_tone'] ?? 'emerald').toString();
    final tone = switch (toneStr) {
      'gold' => AvatarTone.gold,
      'neutral' => AvatarTone.neutral,
      'vibrant' => AvatarTone.vibrant,
      _ => AvatarTone.emerald,
    };
    final name = (json['name'] ?? '').toString();
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 1,
      name: name,
      shortName: (json['short_name'] ?? name).toString(),
      initials: (json['initials'] ?? 'УК').toString(),
      recordingsCount: (json['recordings_count'] as num?)?.toInt() ?? 0,
      points: (json['points'] as num?)?.toInt() ?? 0,
      avatarTone: tone,
      department: json['department']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'name': name,
    'short_name': shortName,
    'initials': initials,
    'recordings_count': recordingsCount,
    'points': points,
    'avatar_tone': avatarTone.name,
    if (department != null) 'department': department,
  };
}

enum AvatarTone { emerald, gold, neutral, vibrant }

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
