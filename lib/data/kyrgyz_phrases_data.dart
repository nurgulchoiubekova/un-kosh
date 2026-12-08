import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';

/// Sample Kyrgyz banking phrases (preserving Ө, Ү, Ң) and initial dataset
/// matching the exact Stitch design screens.
abstract final class KyrgyzPhrasesData {
  /// 10 STT Kyrgyz banking voice commands & everyday payment phrases.
  static const List<VoicePhrase> sttPhrases = [
    VoicePhrase(
      id: 'stt_1',
      category: VoiceTaskCategory.stt,
      text: 'Менин картама 500 сом которуп коюңузчу.',
      topicTag: 'Котормолор',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_2',
      category: VoiceTaskCategory.stt,
      text: 'Эсебимдеги калдыкты текшерип берчи.',
      topicTag: 'Баланс',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_3',
      category: VoiceTaskCategory.stt,
      text: 'Уюлдук телефонумдун балансын эки жүз сомго толуктап койчу.',
      topicTag: 'Байланыш',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_4',
      category: VoiceTaskCategory.stt,
      text: 'Бүгүн эртең менен MBANK аркылуу коммуналдык төлөмдөрдү өтө тез төлөдүм.',
      topicTag: 'Төлөмдөр',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_5',
      category: VoiceTaskCategory.stt,
      text: 'QR-код аркылуу дүкөндөн төлөм жүргүзүү абдан ыңгайлуу экен.',
      topicTag: 'QR Төлөм',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_6',
      category: VoiceTaskCategory.stt,
      text: 'Насыянын кезектеги төлөмүн кайсы күнү төгүшүм керек?',
      topicTag: 'Насыя',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_7',
      category: VoiceTaskCategory.stt,
      text: 'Аманат эсебин ачуу үчүн кандай пайыздык чендер каралган?',
      topicTag: 'Депозит',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_8',
      category: VoiceTaskCategory.stt,
      text: 'Бүгүнкү күнгө карата доллар менен евронун курсун көрсөтчү.',
      topicTag: 'Валюта курсу',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_9',
      category: VoiceTaskCategory.stt,
      text: 'Жаңы виртуалдык картаны MBANK тиркемесинен дароо ачтым.',
      topicTag: 'Карталар',
      points: 10,
    ),
    VoicePhrase(
      id: 'stt_10',
      category: VoiceTaskCategory.stt,
      text: 'Мамлекеттик кызматтар жана салык төлөмдөрүн онлайн аткардым.',
      topicTag: 'Мамкызматтар',
      points: 10,
    ),
  ];

  /// 5 TTS expressive Kyrgyz banking & financial literacy paragraphs.
  static const List<VoicePhrase> ttsPhrases = [
    VoicePhrase(
      id: 'tts_1',
      category: VoiceTaskCategory.tts,
      text: 'MBANK санариптик экосистемасы Кыргызстандын ар бир бурчундагы кардарларга күнү-түнү жеткиликтүү каржылык кызматтарды сунуштайт. Акча которууларды жана төлөмдөрдү үйдөн чыкпай эле бир нече секундада аткарууга болот.',
      topicTag: 'Санарип банкинг',
      points: 20,
    ),
    VoicePhrase(
      id: 'tts_2',
      category: VoiceTaskCategory.tts,
      text: 'Каржылык коопсуздукту сактоо үчүн банк картаңыздын жашыруун кодун жана СМС аркылуу келген бир жолку сырсөздү бөтөн адамдарга эч качан бербеңиз. Шектүү чалуулар болсо, расмий колдоо кызматына кайрылыңыз.',
      topicTag: 'Коопсуздук',
      points: 20,
    ),
    VoicePhrase(
      id: 'tts_3',
      category: VoiceTaskCategory.tts,
      text: 'Кыргыз тилиндеги жасалма интеллект үн жардамчысы кардарлардын суроолоруна так жана түшүнүктүү жооп берүүгө үйрөнүүдө. Сиздин ар бир окуган сүйлөмүңүз эне тилибиздин санариптик келечегин байытууга чоң өбөлгө түзөт.',
      topicTag: 'Кыргызча үн AI',
      points: 20,
    ),
    VoicePhrase(
      id: 'tts_4',
      category: VoiceTaskCategory.tts,
      text: 'Онлайн аманат эсебин ачуу — каражатыңызды коопсуз сактап, ай сайын туруктуу пайыздык киреше табуунун ишенимдүү жолу. Топтолгон үстөк пайыздарды уюлдук тиркемеден каалаган убакта көзөмөлдөп тура аласыз.',
      topicTag: 'Аманат жана үнөмдөө',
      points: 20,
    ),
    VoicePhrase(
      id: 'tts_5',
      category: VoiceTaskCategory.tts,
      text: 'Ысык-Көлдүн жээгинде таңкы аба абдан таза жана салкын болот. Эс алуу учурунда дагы QR-төлөм аркылуу бардык кызматтар үчүн накталай эмес эсептешүү жүргүзүп, MBANK кэшбэк бонустарын топтосоңуз болот.',
      topicTag: 'Саякат жана кэшбэк',
      points: 20,
    ),
  ];

  static List<VoicePhrase> phrasesFor(VoiceTaskCategory category) {
    return switch (category) {
      VoiceTaskCategory.stt => sttPhrases,
      VoiceTaskCategory.tts => ttsPhrases,
    };
  }

  /// Weekly leaderboard matching _2/code.html and _5/code.html.
  static const List<LeaderboardEntry> weeklyLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      name: 'Азамат Токтосунов',
      shortName: 'Азамат Т.',
      initials: 'АТ',
      recordingsCount: 348,
      points: 3480,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      name: 'Айгерим Кадырова',
      shortName: 'Айгерим К.',
      initials: 'АК',
      recordingsCount: 312,
      points: 3120,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 3,
      name: 'Бекзат Муратов',
      shortName: 'Бекзат М.',
      initials: 'БМ',
      recordingsCount: 289,
      points: 2890,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 4,
      name: 'Алина Мамытова',
      shortName: 'Алина М.',
      initials: 'АМ',
      recordingsCount: 168,
      points: 1680,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 6,
      name: 'Гүлзат Садыкова',
      shortName: 'Гүлзат С.',
      initials: 'ГС',
      recordingsCount: 129,
      points: 1290,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 7,
      name: 'Тимур Бакиров',
      shortName: 'Тимур Б.',
      initials: 'ТБ',
      recordingsCount: 115,
      points: 1150,
      avatarTone: AvatarTone.neutral,
    ),
    LeaderboardEntry(
      rank: 8,
      name: 'Жыпара Касымова',
      shortName: 'Жыпара К.',
      initials: 'ЖК',
      recordingsCount: 98,
      points: 980,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 9,
      name: 'Эрлан Нуров',
      shortName: 'Эрлан Н.',
      initials: 'ЭН',
      recordingsCount: 84,
      points: 840,
      avatarTone: AvatarTone.neutral,
    ),
    LeaderboardEntry(
      rank: 10,
      name: 'Мээрим Рахимова',
      shortName: 'Мээрим Р.',
      initials: 'МР',
      recordingsCount: 76,
      points: 760,
      avatarTone: AvatarTone.gold,
    ),
  ];

  /// Monthly leaderboard dataset for the "Айлык" tab on _5/code.html.
  static const List<LeaderboardEntry> monthlyLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      name: 'Азамат Токтосунов',
      shortName: 'Азамат Т.',
      initials: 'АТ',
      recordingsCount: 1240,
      points: 12400,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      name: 'Бекзат Муратов',
      shortName: 'Бекзат М.',
      initials: 'БМ',
      recordingsCount: 1120,
      points: 11200,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 3,
      name: 'Айгерим Кадырова',
      shortName: 'Айгерим К.',
      initials: 'АК',
      recordingsCount: 1085,
      points: 10850,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 4,
      name: 'Нурбек Өмүралиев',
      shortName: 'Нурбек Ө.',
      initials: 'НӨ',
      recordingsCount: 740,
      points: 7400,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 6,
      name: 'Алина Мамытова',
      shortName: 'Алина М.',
      initials: 'АМ',
      recordingsCount: 615,
      points: 6150,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 7,
      name: 'Гүлзат Садыкова',
      shortName: 'Гүлзат С.',
      initials: 'ГС',
      recordingsCount: 540,
      points: 5400,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 8,
      name: 'Тимур Бакиров',
      shortName: 'Тимур Б.',
      initials: 'ТБ',
      recordingsCount: 490,
      points: 4900,
      avatarTone: AvatarTone.neutral,
    ),
  ];

  /// Department leaderboard dataset for the "Бөлүмдөр" tab on _5/code.html.
  static const List<LeaderboardEntry> departmentLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      name: 'Маалыматтарды анализдөө бөлүмү',
      shortName: 'Data & AI',
      initials: 'AI',
      recordingsCount: 2480,
      points: 24800,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      name: 'Санарип продуктылар бөлүмү',
      shortName: 'Digital',
      initials: 'DP',
      recordingsCount: 2150,
      points: 21500,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 3,
      name: 'Кардарларды колдоо борбору',
      shortName: 'Колдоо',
      initials: 'КК',
      recordingsCount: 1940,
      points: 19400,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 4,
      name: 'Мобилдик иштеп чыгуу бөлүмү',
      shortName: 'Mobile',
      initials: 'МБ',
      recordingsCount: 1560,
      points: 15600,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 5,
      name: 'Киберкоопсуздук кызматы',
      shortName: 'SecOps',
      initials: 'КК',
      recordingsCount: 1210,
      points: 12100,
      avatarTone: AvatarTone.neutral,
    ),
    LeaderboardEntry(
      rank: 6,
      name: 'Аймактык филиалдар тармагы',
      shortName: 'Филиалдар',
      initials: 'АФ',
      recordingsCount: 980,
      points: 9800,
      avatarTone: AvatarTone.gold,
    ),
  ];

  /// Initial recordings matching _7/code.html ("Менин жаздырууларым").
  static const List<RecordedSubmission> initialSubmissions = [
    RecordedSubmission(
      id: 'rec_1',
      phraseId: 'stt_1',
      category: VoiceTaskCategory.stt,
      text: 'Менин картама 500 сом которуп коюңузчу.',
      dateLabel: '06.12.2026',
      durationSeconds: 5,
      status: RecordingVerificationStatus.needsRerecord,
      points: 10,
      waveformHeights: [8, 16, 12, 20, 8, 16, 12, 20, 8, 12],
    ),
    RecordedSubmission(
      id: 'rec_2',
      phraseId: 'tts_5',
      category: VoiceTaskCategory.tts,
      text: 'Ысык-Көлдүн жээгинде таңкы аба абдан таза жана салкын болот.',
      dateLabel: '06.12.2026',
      durationSeconds: 7,
      status: RecordingVerificationStatus.pendingReview,
      points: 20,
      waveformHeights: [12, 20, 16, 8, 16, 20, 12, 16, 8, 12],
    ),
    RecordedSubmission(
      id: 'rec_3',
      phraseId: 'stt_2',
      category: VoiceTaskCategory.stt,
      text: 'Эсебимдеги калдыкты текшерип берчи.',
      dateLabel: '05.12.2026',
      durationSeconds: 4,
      status: RecordingVerificationStatus.approved,
      points: 10,
      waveformHeights: [16, 20, 12, 16, 8, 20, 12, 16, 8, 12],
    ),
    RecordedSubmission(
      id: 'rec_4',
      phraseId: 'stt_5',
      category: VoiceTaskCategory.stt,
      text: 'QR-код аркылуу дүкөндөн төлөм жүргүзүү абдан ыңгайлуу экен.',
      dateLabel: '05.12.2026',
      durationSeconds: 5,
      status: RecordingVerificationStatus.approved,
      points: 10,
      waveformHeights: [10, 18, 14, 20, 12, 16, 10, 14, 12, 8],
    ),
    RecordedSubmission(
      id: 'rec_5',
      phraseId: 'tts_1',
      category: VoiceTaskCategory.tts,
      text: 'MBANK санариптик экосистемасы Кыргызстандын ар бир бурчундагы кардарларга күнү-түнү жеткиликтүү каржылык кызматтарды сунуштайт.',
      dateLabel: '04.12.2026',
      durationSeconds: 9,
      status: RecordingVerificationStatus.pendingReview,
      points: 20,
      waveformHeights: [14, 20, 16, 12, 18, 20, 14, 12, 16, 10],
    ),
    RecordedSubmission(
      id: 'rec_6',
      phraseId: 'stt_6',
      category: VoiceTaskCategory.stt,
      text: 'Насыянын кезектеги төлөмүн кайсы күнү төгүшүм керек?',
      dateLabel: '04.12.2026',
      durationSeconds: 4,
      status: RecordingVerificationStatus.needsRerecord,
      points: 10,
      waveformHeights: [8, 12, 10, 18, 14, 12, 8, 14, 10, 8],
    ),
  ];

  /// Achievements matching _6/code.html ("Жетишкендиктер").
  static const List<AchievementBadgeModel> achievements = [
    AchievementBadgeModel(
      title: 'Алтын Үн',
      subtitle: '100+ үн',
      icon: Icons.graphic_eq_rounded,
      isUnlocked: true,
      tone: AvatarTone.gold,
    ),
    AchievementBadgeModel(
      title: 'Тактык Чебери',
      subtitle: '98% тактык',
      icon: Icons.verified_rounded,
      isUnlocked: true,
      tone: AvatarTone.emerald,
    ),
    AchievementBadgeModel(
      title: 'Марафончу',
      subtitle: '7 / 14 күн',
      icon: Icons.bolt_rounded,
      isUnlocked: false,
      tone: AvatarTone.neutral,
      progress: 0.5,
    ),
  ];

  /// Rewards & bonuses matching _6/code.html ("Сыйлыктар жана Бонустар").
  static const List<RewardItemModel> rewards = [
    RewardItemModel(
      id: 'reward_cashback',
      title: 'MBANK +5% кэшбэк',
      subtitle: 'MMarket өнөктөштөрүнөн',
      badgeText: '1 000 упай',
      actionLabel: 'Алмаштыруу',
      icon: Icons.payments_rounded,
      isPrimaryAction: true,
      pointsCost: 1000,
    ),
    RewardItemModel(
      id: 'reward_airpods',
      title: 'Айлык байге: AirPods Pro',
      subtitle: 'Ай жыйынтыгы: Топ-3',
      badgeText: 'Топ-3',
      actionLabel: 'Конкурс шарты',
      icon: Icons.emoji_events_rounded,
      isPrimaryAction: false,
    ),
  ];
}

/// Number formatting helpers matching Stitch designs ("1 240" or "1,420").
String formatSpaceThousands(int value) {
  final str = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}

String formatCommaThousands(int value) {
  final str = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(str[i]);
  }
  return buffer.toString();
}
