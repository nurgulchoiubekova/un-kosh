import 'package:material_ui/material_ui.dart';

import '../models/voice_models.dart';

/// Sample Kyrgyz banking phrases (preserving Ө, Ү, Ң) aligned with
/// `un_kosh_backend` integer prompt IDs (`1`..`20`) and fallback datasets.
abstract final class KyrgyzPhrasesData {
  /// 10 STT Kyrgyz banking voice commands & everyday payment phrases.
  static const List<VoicePhrase> sttPhrases = [
    VoicePhrase(
      id: '1',
      category: VoiceTaskCategory.stt,
      text: 'Менин балансым канча?',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — эсептеги калдыкты текшерүү',
      points: 10,
    ),
    VoicePhrase(
      id: '2',
      category: VoiceTaskCategory.stt,
      text: 'Телефон номери боюнча беш жүз сом котор.',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — акча которуу',
      points: 10,
    ),
    VoicePhrase(
      id: '3',
      category: VoiceTaskCategory.stt,
      text: 'Акыркы операциялардын тарыхын көрсөт.',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — төлөмдөр тарыхы',
      points: 10,
    ),
    VoicePhrase(
      id: '4',
      category: VoiceTaskCategory.stt,
      text: 'Картамды убактылуу бөгөттөп койчу.',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — коопсуздук',
      points: 10,
    ),
    VoicePhrase(
      id: '5',
      category: VoiceTaskCategory.stt,
      text: 'Электр энергиясына төлөм жүргүзүү.',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — коммуналдык төлөм',
      points: 10,
    ),
    VoicePhrase(
      id: '6',
      category: VoiceTaskCategory.stt,
      text: 'Насыя боюнча кийинки төлөм качан?',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — кредит графиги',
      points: 10,
    ),
    VoicePhrase(
      id: '7',
      category: VoiceTaskCategory.stt,
      text: 'Жакынкы банкомат кайсы жерде жайгашкан?',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — банкомат издөө',
      points: 10,
    ),
    VoicePhrase(
      id: '8',
      category: VoiceTaskCategory.stt,
      text: 'Бүгүнкү доллар менен евронун курсу кандай?',
      topicTag: 'Банкинг',
      hint: 'Кыска үн буйругу — валюта курсу',
      points: 10,
    ),
    VoicePhrase(
      id: '9',
      category: VoiceTaskCategory.stt,
      text: 'Мобилдик балансты эки жүз сомго толукта.',
      topicTag: 'Күнүмдүк',
      hint: 'Күнүмдүк буйрук — уюлдук байланыш',
      points: 10,
    ),
    VoicePhrase(
      id: '10',
      category: VoiceTaskCategory.stt,
      text: 'Бүгүн Бишкекте аба ырайы кандай болот?',
      topicTag: 'Күнүмдүк',
      hint: 'Күнүмдүк буйрук — аба ырайы',
      points: 10,
    ),
  ];

  /// 10 TTS expressive Kyrgyz banking & AI assistant sentences matching `un_kosh_backend`.
  static const List<VoicePhrase> ttsPhrases = [
    VoicePhrase(
      id: '11',
      category: VoiceTaskCategory.tts,
      text: 'Саламатсызбы! Сизди МБАНКтын үн жардамчысы тосуп алат, сизге кандай жардам бере алам?',
      topicTag: 'Банкинг',
      hint: 'Жылуу жана так интонация менен окуңуз',
      points: 20,
    ),
    VoicePhrase(
      id: '12',
      category: VoiceTaskCategory.tts,
      text: 'Которуу ийгиликтүү аткарылды, каражат алуучунун эсебине бир нече секунданын ичинде түшөт.',
      topicTag: 'Банкинг',
      hint: 'Ишенимдүү жана салмактуу темпте окуңуз',
      points: 20,
    ),
    VoicePhrase(
      id: '13',
      category: VoiceTaskCategory.tts,
      text: 'Коопсуздук максатында СМС аркылуу келген бир жолку тастыктоо кодун эч кимге айтпаңыз.',
      topicTag: 'Банкинг',
      hint: 'Эскертүү иретинде даана окуңуз',
      points: 20,
    ),
    VoicePhrase(
      id: '14',
      category: VoiceTaskCategory.tts,
      text: 'Сиздин эсебиңизде жетиштүү каражат жок, сураныч, балансты толуктап кайра аракет кылыңыз.',
      topicTag: 'Банкинг',
      hint: 'Сылык маалыматтык интонация',
      points: 20,
    ),
    VoicePhrase(
      id: '15',
      category: VoiceTaskCategory.tts,
      text: 'Урматтуу кардар, насыя боюнча айлык төлөмдү ушул жуманын жума күнүнө чейин төгүүнү унутпаңыз.',
      topicTag: 'Банкинг',
      hint: 'Расмий жана сылык эскертүү',
      points: 20,
    ),
    VoicePhrase(
      id: '16',
      category: VoiceTaskCategory.tts,
      text: 'Коммуналдык кызматтар жана интернет үчүн төлөмдөрдү МБАНК тиркемесинен комиссиясыз төлөй аласыз.',
      topicTag: 'Банкинг',
      hint: 'Табигый баяндоо интонациясы',
      points: 20,
    ),
    VoicePhrase(
      id: '17',
      category: VoiceTaskCategory.tts,
      text: 'Сиздин жаңы банктык картаңыз даяр болду, аны өзүңүз тандаган филиалдан паспортуңуз менен алып кетсеңиз болот.',
      topicTag: 'Банкинг',
      hint: 'Үтүрлөрдөн кыска тыным жасап окуңуз',
      points: 20,
    ),
    VoicePhrase(
      id: '18',
      category: VoiceTaskCategory.tts,
      text: 'Эгер бул операцияны сиз аткарбаган болсоңуз, дароо биздин күнү-түнү иштеген байланыш борборубузга чалыңыз.',
      topicTag: 'Банкинг',
      hint: 'Маанилүү коопсуздук билдирүүсү',
      points: 20,
    ),
    VoicePhrase(
      id: '19',
      category: VoiceTaskCategory.tts,
      text: 'Кыргыз тилиндеги үн технологияларын өнүктүрүүгө кошкон баалуу салымыңыз үчүн чоң рахмат!',
      topicTag: 'Күнүмдүк',
      hint: 'Ыраазычылык сезими менен жагымдуу окуңуз',
      points: 20,
    ),
    VoicePhrase(
      id: '20',
      category: VoiceTaskCategory.tts,
      text: 'Күнүңүз ийгиликтүү өтсүн! Кошумча суроолоруңуз болсо, каалаган убакта кайрылсаңыз болот.',
      topicTag: 'Күнүмдүк',
      hint: 'Жылуу коштошуу интонациясы',
      points: 20,
    ),
  ];

  /// 7 Oral Heritage elder interview questions ("Чоң энемден интервью • Мурас")
  /// matching `un_kosh_backend` (`id: 21..27`, `category: INTERVIEW`, `+50` points).
  static const List<VoicePhrase> interviewPhrases = [
    VoicePhrase(
      id: '21',
      category: VoiceTaskCategory.interview,
      text: 'Балалыгыңыздагы эң эсте калган окуя кайсы?',
      topicTag: 'Мурас',
      hint: 'Чоң эне же чоң атанын балалык чагын эркин айтып берүүсүн сураныңыз (3 мүнөткө чейин)',
      points: 50,
    ),
    VoicePhrase(
      id: '22',
      category: VoiceTaskCategory.interview,
      text:
          'Мектепке кантип барчу элеңиз, ошол кездеги айыл жашоосу кандай эле?',
      topicTag: 'Мурас',
      hint: 'Айыл турмушу, окуучулук күндөр жана замандаштары тууралуу маек',
      points: 50,
    ),
    VoicePhrase(
      id: '23',
      category: VoiceTaskCategory.interview,
      text: 'Жаш кезиңиздеги эң кымбат кеңеш же насаат кайсы болгон?',
      topicTag: 'Мурас',
      hint: 'Ата-энесинен же устаттарынан уккан накыл сөздөр тууралуу',
      points: 50,
    ),
    VoicePhrase(
      id: '24',
      category: VoiceTaskCategory.interview,
      text: 'Биздин уруунун же айылдын тарыхынан эмнелерди билесиз?',
      topicTag: 'Мурас',
      hint: 'Жер-суу аттары, санжыра жана эл оозундагы тарыхый баяндар',
      points: 50,
    ),
    VoicePhrase(
      id: '25',
      category: VoiceTaskCategory.interview,
      text: 'Илгерки кыргыз каада-салттары, той-аштары же кол өнөрчүлүгү кандай өтчү эле?',
      topicTag: 'Мурас',
      hint:
          'Улуттук салт-санаа, шырдак-килем, боз үй жана конок тосуу маданияты',
      points: 50,
    ),
    VoicePhrase(
      id: '26',
      category: VoiceTaskCategory.interview,
      text: 'Жашооңуздагы эң кубанычтуу жана сыймыктанган учуруңуз кайсы болду эле?',
      topicTag: 'Мурас',
      hint: 'Үй-бүлө, эмгек жолу жана эстен кеткис көз ирмемдер тууралуу',
      points: 50,
    ),
    VoicePhrase(
      id: '27',
      category: VoiceTaskCategory.interview,
      text: 'Азыркы жаштарга кандай ак бата жана каалоо-тилек айтасыз?',
      topicTag: 'Мурас',
      hint: 'Улуу муундун кийинки муунга арнаган насааты жана ак батасы',
      points: 50,
    ),
  ];

  static List<VoicePhrase> phrasesFor(VoiceTaskCategory category) {
    return switch (category) {
      VoiceTaskCategory.stt => sttPhrases,
      VoiceTaskCategory.tts => ttsPhrases,
      VoiceTaskCategory.interview => interviewPhrases,
    };
  }

  /// Offline demo weekly leaderboard fallback.
  static const List<LeaderboardEntry> weeklyLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      userName: 'Азамат Токтосунов',
      shortName: 'Азамат Т.',
      initials: 'АТ',
      recordingsCount: 348,
      points: 3480,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      userName: 'Айгерим Кадырова',
      shortName: 'Айгерим К.',
      initials: 'АК',
      recordingsCount: 312,
      points: 3120,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 3,
      userName: 'Бекзат Муратов',
      shortName: 'Бекзат М.',
      initials: 'БМ',
      recordingsCount: 289,
      points: 2890,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 4,
      userName: 'Алина Мамытова',
      shortName: 'Алина М.',
      initials: 'АМ',
      recordingsCount: 168,
      points: 1680,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 6,
      userName: 'Гүлзат Садыкова',
      shortName: 'Гүлзат С.',
      initials: 'ГС',
      recordingsCount: 129,
      points: 1290,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 7,
      userName: 'Тимур Бакиров',
      shortName: 'Тимур Б.',
      initials: 'ТБ',
      recordingsCount: 115,
      points: 1150,
      avatarTone: AvatarTone.neutral,
    ),
    LeaderboardEntry(
      rank: 8,
      userName: 'Жыпара Касымова',
      shortName: 'Жыпара К.',
      initials: 'ЖК',
      recordingsCount: 98,
      points: 980,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 9,
      userName: 'Эрлан Нуров',
      shortName: 'Эрлан Н.',
      initials: 'ЭН',
      recordingsCount: 84,
      points: 840,
      avatarTone: AvatarTone.neutral,
    ),
    LeaderboardEntry(
      rank: 10,
      userName: 'Мээрим Рахимова',
      shortName: 'Мээрим Р.',
      initials: 'МР',
      recordingsCount: 76,
      points: 760,
      avatarTone: AvatarTone.gold,
    ),
  ];

  static const List<LeaderboardEntry> monthlyLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      userName: 'Азамат Токтосунов',
      shortName: 'Азамат Т.',
      initials: 'АТ',
      recordingsCount: 1240,
      points: 12400,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      userName: 'Бекзат Муратов',
      shortName: 'Бекзат М.',
      initials: 'БМ',
      recordingsCount: 1120,
      points: 11200,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 3,
      userName: 'Айгерим Кадырова',
      shortName: 'Айгерим К.',
      initials: 'АК',
      recordingsCount: 1085,
      points: 10850,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 4,
      userName: 'Нурбек Өмүралиев',
      shortName: 'Нурбек Ө.',
      initials: 'НӨ',
      recordingsCount: 740,
      points: 7400,
      avatarTone: AvatarTone.emerald,
    ),
  ];

  static const List<LeaderboardEntry> departmentLeaderboard = [
    LeaderboardEntry(
      rank: 1,
      userName: 'Маалыматтарды анализдөө бөлүмү',
      shortName: 'Data & AI',
      initials: 'AI',
      recordingsCount: 2480,
      points: 24800,
      avatarTone: AvatarTone.gold,
    ),
    LeaderboardEntry(
      rank: 2,
      userName: 'Санарип продуктылар бөлүмү',
      shortName: 'Digital',
      initials: 'DP',
      recordingsCount: 2150,
      points: 21500,
      avatarTone: AvatarTone.emerald,
    ),
    LeaderboardEntry(
      rank: 3,
      userName: 'Кардарларды колдоо борбору',
      shortName: 'Колдоо',
      initials: 'КК',
      recordingsCount: 1940,
      points: 19400,
      avatarTone: AvatarTone.gold,
    ),
  ];

  /// Offline demo submissions fallback.
  static const List<RecordedSubmission> initialSubmissions = [
    RecordedSubmission(
      id: '1',
      promptId: '2',
      category: VoiceTaskCategory.stt,
      promptText: 'Телефон номери боюнча беш жүз сом котор.',
      dateLabel: '06.12.2026',
      durationSec: 5,
      status: RecordingVerificationStatus.needsRerecord,
      points: 10,
      waveformHeights: [8, 16, 12, 20, 8, 16, 12, 20, 8, 12],
    ),
    RecordedSubmission(
      id: '2',
      promptId: '11',
      category: VoiceTaskCategory.tts,
      promptText: 'Саламатсызбы! Сизди МБАНКтын үн жардамчысы тосуп алат, сизге кандай жардам бере алам?',
      dateLabel: '06.12.2026',
      durationSec: 7,
      status: RecordingVerificationStatus.pendingReview,
      points: 20,
      waveformHeights: [12, 20, 16, 8, 16, 20, 12, 16, 8, 12],
    ),
    RecordedSubmission(
      id: '3',
      promptId: '1',
      category: VoiceTaskCategory.stt,
      promptText: 'Менин балансым канча?',
      dateLabel: '05.12.2026',
      durationSec: 4,
      status: RecordingVerificationStatus.approved,
      points: 10,
      waveformHeights: [16, 20, 12, 16, 8, 20, 12, 16, 8, 12],
    ),
  ];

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
