import '../models/reader_extras.dart';

/// Curated, non-sectarian, simple-English reference material for curious
/// non-Muslims. Contains no invented hadith or tafsir claims.
abstract final class CuratedGuides {
  static const List<FeelingGuide> feelings = [
    FeelingGuide(
      id: 'anxious',
      label: 'Anxious',
      subtitle: 'Too much on your mind?',
      reflection:
          'When life feels heavy and your thoughts will not slow down, it helps to remember you do not have to carry the whole universe by yourself. In Quran 51:56, God reminds us that He created us, not because He needs anything from us, but so we can stay anchored to Him.',
      ayatSlug: '51-56',
      ayatRef: 'Quran 51:56 (Adh-Dhariyat)',
      ayatQuote: 'I created jinn and mankind only to worship Me.',
    ),
    FeelingGuide(
      id: 'lonely',
      label: 'Lonely',
      subtitle: 'Feeling unseen or far away?',
      reflection:
          'Even when nobody around you understands what you are carrying, you were not made by accident or left here by mistake. Quran 52:35 gently asks where we came from, pointing to a Creator who intentionally brought you into existence.',
      ayatSlug: '52-35',
      ayatRef: 'Quran 52:35 (At-Tur)',
      ayatQuote:
          'Or were they created by nothing, or were they the creators of themselves?',
    ),
    FeelingGuide(
      id: 'grateful',
      label: 'Grateful',
      subtitle: 'Thankful for today?',
      reflection:
          'Gratitude naturally makes us ask: who do we thank for the breath, people, and quiet moments we did not invent? Quran 51:56 connects gratitude to purpose, knowing and appreciating the One who made us.',
      ayatSlug: '51-56',
      ayatRef: 'Quran 51:56 (Adh-Dhariyat)',
      ayatQuote: 'I created jinn and mankind only to worship Me.',
    ),
    FeelingGuide(
      id: 'searching',
      label: 'Searching',
      subtitle: 'Looking for honest answers?',
      reflection:
          'Curiosity is a good place to start. Quran 52:35 does not force you, it simply puts one clear question on the table so you can think honestly about why anything exists at all.',
      ayatSlug: '52-35',
      ayatRef: 'Quran 52:35 (At-Tur)',
      ayatQuote:
          'Or were they created by nothing, or were they the creators of themselves?',
    ),
  ];

  static const List<MisconceptionItem> misconceptions = [
    MisconceptionItem(
      question: 'Does Islam force people to believe?',
      answer:
          'No. The Quran states clearly that no one may be forced in religion, faith is only meaningful when chosen freely with an open heart.',
      reference: 'Quran 2:256 (Al-Baqarah)',
      ayatSlug: null,
    ),
    MisconceptionItem(
      question: 'Who is Jesus in Islam?',
      answer:
          'Muslims love and honor Jesus (Isa) as a righteous messenger of God, born miraculously, who called people to worship God alone.',
      reference: 'Quran 4:171 (An-Nisa)',
      ayatSlug: null,
    ),
    MisconceptionItem(
      question: 'What is the purpose of life?',
      answer:
          'The Quran explains that humans and jinn were created to know, love, and worship the One Creator, not because God needs us, but for our own meaning.',
      reference: 'Quran 51:56 (Adh-Dhariyat)',
      ayatSlug: '51-56',
    ),
    MisconceptionItem(
      question: 'Who created you?',
      answer:
          'Rather than lecturing, the Quran asks whether we came from nothing or created ourselves, inviting honest reflection on our Creator.',
      reference: 'Quran 52:35 (At-Tur)',
      ayatSlug: '52-35',
    ),
  ];

  static const List<({String name, String arabic, String meaning, String source, bool pending})>
      namesOfAllah = [
    (
      name: 'Al-Khaliq',
      arabic: 'الخالق',
      meaning: 'The Creator, the One who brought us into existence after we were nothing.',
      source: 'Quran 52:35 (Ibn Kathir)',
      pending: false,
    ),
    (
      name: 'Ar-Razzaq',
      arabic: 'الرزاق',
      meaning: 'The All-Provider, the One who sustains every creature while needing nothing.',
      source: 'Quran 51:58 (linked in 51:56 Ibn Kathir)',
      pending: false,
    ),
    (
      name: 'Al-Matin',
      arabic: 'المتين',
      meaning: 'The Most Strong, Owner of steady, unshakeable power.',
      source: 'Quran 51:58 (linked in 51:56 Ibn Kathir)',
      pending: false,
    ),
    (
      name: 'Remaining 96 Names',
      arabic: 'أسماء الله الحسنى',
      meaning: 'Research pending, each name will be added only with verified Quranic/tafsir citations.',
      source: 'Research pending',
      pending: true,
    ),
  ];

  static const List<({String title, String note, bool pending})> duas = [
    (
      title: 'Dua for Guidance & Clarity',
      note: 'Research pending, verified Arabic text, simple English meaning, and authentic source link will be added here.',
      pending: true,
    ),
    (
      title: 'Dua for Peace in Hard Times',
      note: 'Research pending, verified Arabic text, simple English meaning, and authentic source link will be added here.',
      pending: true,
    ),
  ];

  static const ({String text, String source, String ayatSlug}) hadithOfTheDay = (
    text:
        'Jubayr ibn Mut\'im (not yet Muslim at the time) heard the Prophet recite Surah At-Tur (52:35-37) in the Maghrib prayer and said: "I felt my heart would fly away."',
    source: 'Sahih al-Bukhari (cited in Tafsir Ibn Kathir on 52:35)',
    ayatSlug: '52-35',
  );

  static const List<({int number, String question, String? slug, String status})>
      beginnerPath = [
    (
      number: 1,
      question: 'Why are we here at all?',
      slug: '51-56',
      status: 'Published · Quran 51:56',
    ),
    (
      number: 2,
      question: 'Could everything really come from nothing, or from ourselves?',
      slug: '52-35',
      status: 'Approved · 28 Dec 2026 · Quran 52:35',
    ),
    (
      number: 3,
      question: 'Who is the Creator behind all of this?',
      slug: null,
      status: 'Upcoming thematic opening #3',
    ),
    (
      number: 4,
      question: 'If God is merciful, why is life hard?',
      slug: null,
      status: 'Upcoming thematic opening #4',
    ),
    (
      number: 5,
      question: 'What does Islam say about Jesus and earlier prophets?',
      slug: null,
      status: 'Upcoming thematic opening #5',
    ),
    (
      number: 6,
      question: 'What happens after we die?',
      slug: null,
      status: 'Upcoming thematic opening #6',
    ),
    (
      number: 7,
      question: 'How do you actually read the Quran without feeling lost?',
      slug: null,
      status: 'Upcoming thematic opening #7 (before Al-Alaq 96:1)',
    ),
  ];

  static const List<GuidedJourney> journeys = [
    GuidedJourney(
      id: 'purpose-of-life',
      title: 'Purpose of Life',
      subtitle: 'Why do humans exist?',
      description:
          'Starts with Quran 51:56 and explores what "worship" means in everyday human life, knowing, loving, and staying anchored to your Creator.',
      ayatSlugs: ['51-56', '52-35'],
      statusNote: '2 opening ayat ready · grows as daily entries publish',
    ),
    GuidedJourney(
      id: 'who-is-god',
      title: 'Who is God?',
      subtitle: 'Creator, Sustainer, One',
      description:
          'Looks at how the Quran introduces Allah, not as a distant tribal deity or a human-like figure, but as the self-sufficient Creator of everything.',
      ayatSlugs: ['52-35', '51-56'],
      statusNote: '2 opening ayat ready · expanding with Al-Alaq & Al-Ikhlas',
    ),
    GuidedJourney(
      id: 'jesus-in-islam',
      title: 'Jesus in Islam',
      subtitle: 'Respect, love & clarity',
      description:
          'Muslims deeply honor Jesus (Isa) as a righteous messenger of God. Dedicated ayat entries for Surah Maryam and Al-Imran will appear here as the revelation sequence reaches them.',
      ayatSlugs: [],
      statusNote: 'Scheduled in the daily revelation journey (entries pending)',
    ),
    GuidedJourney(
      id: 'life-after-death',
      title: 'Life After Death',
      subtitle: 'Accountability & hope',
      description:
          'Explores why the Quran links justice, mercy, and life beyond this world, answering whether our choices truly matter.',
      ayatSlugs: ['51-56'],
      statusNote: '1 first ayat linked · more entries scheduled',
    ),
  ];

  static const List<SurahIntro> surahIntros = [
    SurahIntro(
      surahNumber: 51,
      name: 'Adh-Dhariyat',
      arabicName: 'الذاريات',
      meaning: 'The Winnowing Winds',
      period: 'Meccan (majority scholarly view)',
      summary:
          'Opens with quiet natural imagery, winds, clouds, ships, and moves to human purpose, stories of earlier prophets, and a reminder that God needs nothing from us while providing everything we need.',
    ),
    SurahIntro(
      surahNumber: 52,
      name: 'At-Tur',
      arabicName: 'الطور',
      meaning: 'The Mount',
      period: 'Meccan (majority scholarly view)',
      summary:
          'Addresses skeptics in Makkah with calm, direct questions about existence, creation, and revelation, inviting listeners to pause and think honestly rather than dismiss the message out of habit.',
    ),
  ];

  static const List<({int order, String surahRef, String name, String period, String note})>
      earlyRevelationSequence = [
    (
      order: 1,
      surahRef: 'Surah 96 (96:1)',
      name: 'Al-Alaq',
      period: 'Makkah (Early Meccan)',
      note: 'First revelation ("Read!"). Full surah introduction: Research pending.',
    ),
    (
      order: 2,
      surahRef: 'Surah 68',
      name: 'Al-Qalam',
      period: 'Makkah (Early Meccan)',
      note: 'Full surah introduction & daily ayat: Research pending.',
    ),
    (
      order: 3,
      surahRef: 'Surah 73',
      name: 'Al-Muzzammil',
      period: 'Makkah (Early Meccan)',
      note: 'Full surah introduction & daily ayat: Research pending.',
    ),
    (
      order: 4,
      surahRef: 'Surah 74',
      name: 'Al-Muddaththir',
      period: 'Makkah (Early Meccan)',
      note: 'Full surah introduction & daily ayat: Research pending.',
    ),
    (
      order: 5,
      surahRef: 'Surah 1',
      name: 'Al-Fatiha',
      period: 'Makkah (Early Meccan)',
      note: 'Full surah introduction & daily ayat: Research pending.',
    ),
  ];

  static const List<GlossaryTerm> glossary = [
    GlossaryTerm(
      term: 'Ayat (Ayah)',
      arabic: 'آية',
      meaning:
          'Literally "a sign" or "evidence." Used for each individual verse of the Quran, because every verse is meant as a sign to reflect on.',
    ),
    GlossaryTerm(
      term: 'Surah',
      arabic: 'سورة',
      meaning:
          'A chapter of the Quran. There are 114 surahs of varying lengths, containing 6,236 ayat in total.',
    ),
    GlossaryTerm(
      term: 'Tafsir',
      arabic: 'تفسير',
      meaning:
          'Scholarly explanation and commentary on the Quran, grounded in Arabic language, historical context, and authentic narrations.',
    ),
    GlossaryTerm(
      term: 'Ibadah',
      arabic: 'عبادة',
      meaning:
          'Often translated "worship," it means far more than ritual prayer, it covers conscious devotion, gratitude, honesty, and orienting your life toward God.',
    ),
    GlossaryTerm(
      term: 'Fitrah',
      arabic: 'فطرة',
      meaning:
          'The natural, inborn human inclination to recognize goodness, truth, and the Creator.',
    ),
    GlossaryTerm(
      term: 'Sabab al-Nuzul',
      arabic: 'سبب النزول',
      meaning:
          'The historical occasion or question that prompted a specific Quranic verse to be revealed. When no single incident is confirmed, we mark it uncertain.',
    ),
    GlossaryTerm(
      term: 'Revelation Order',
      arabic: 'ترتيب النزول',
      meaning:
          'The historical sequence in which verses were revealed over 23 years, starting with "Read!" (Al-Alaq 96:1), rather than the printed book order.',
    ),
  ];

  static const List<CommonFaq> faqs = [
    CommonFaq(
      question: 'Do I have to be Muslim or want to convert to read this?',
      answer:
          'Not at all. This project is written for curious minds of any background, or no religious background. Read at your own pace, ask questions, and take what makes sense to you. No pressure.',
    ),
    CommonFaq(
      question: 'Why start with 7 thematic posts before Al-Alaq 96:1?',
      answer:
          'Going verse by verse in revelation order takes 17 years (6,236 days). The 7 opening posts answer the biggest universal questions first, like "Why are we here?" and "Who created you?", before the daily journey begins, in the order the Quran was revealed.',
    ),
    CommonFaq(
      question: 'Why do some tafsir slots say "Research pending"?',
      answer:
          'We never invent, guess, or paraphrase a scholar from memory. If we have not yet verified a commentary directly from a real source we can cite and link, we leave that slot honestly marked "Research pending."',
    ),
    CommonFaq(
      question: 'Why is there no portrait or artwork of Allah or the prophets?',
      answer:
          'In Islam, God is beyond physical form or comparison, and prophets are honored without visual depiction. Our visual design uses only quiet night-sky and dawn horizon geometry.',
    ),
    CommonFaq(
      question: 'How can I ask a question or report a mistake?',
      answer:
          'You can use the Ask a Question form in the Explore tab, the Report Error button on any page, or email dawah@mhr.bd directly.',
    ),
  ];

  /// Learning structure only. Lesson text, class dates, certificate rules,
  /// and teacher tools stay research pending until verified and approved.
  static const List<LearningProgramItem> learningPrograms = [
    LearningProgramItem(
      title: 'Beginner course',
      summary:
          'A gentle path through the 7 opening questions, one small lesson at a time.',
      statusNote: 'Course structure ready · Lesson research pending',
    ),
    LearningProgramItem(
      title: 'Live classes',
      summary:
          'A place for class times, simple joining steps, and questions after class.',
      statusNote: 'No class scheduled yet · Schedule research pending',
    ),
    LearningProgramItem(
      title: 'Certificates',
      summary:
          'A simple record when a learner finishes a verified course.',
      statusNote: 'Certificate rules research pending',
    ),
    LearningProgramItem(
      title: 'Teacher dashboard',
      summary:
          'A web-only place for teachers to see lessons, learner questions, and progress.',
      statusNote: 'Teacher tools research pending · Admin web only',
    ),
  ];

  /// Street dawah structure only. Pamphlet text, poster wording, and
  /// campaign rules stay research pending until sources are verified.
  static const List<StreetKitItem> streetDawahKit = [
    StreetKitItem(
      title: 'Printable pamphlets',
      summary:
          'One simple question on paper, with a short link to read more online.',
      statusNote: 'Pamphlet text research pending',
    ),
    StreetKitItem(
      title: 'QR poster',
      summary:
          'A clear poster people can scan to open today\'s ayat on their phone.',
      statusNote: 'Poster wording research pending',
    ),
    StreetKitItem(
      title: 'QR campaign links',
      summary:
          'A separate link for each place, so we can learn which posters help people most.',
      statusNote: 'Campaign tracking research pending',
    ),
    StreetKitItem(
      title: 'Volunteer kit',
      summary:
          'A simple checklist for a kind, calm conversation. Listen first, never pressure.',
      statusNote: 'Volunteer guide research pending',
    ),
  ];

  /// Social sharing structure only. Calendar entries, reel scripts,
  /// podcast episodes, and newsletter text stay research pending until
  /// each ayat and its sources are verified.
  static const List<SocialChannelItem> socialChannels = [
    SocialChannelItem(
      title: 'Social calendar',
      summary:
          'One gentle post a day, planned ahead so no ayat is skipped or repeated.',
      statusNote: 'Calendar content research pending',
    ),
    SocialChannelItem(
      title: 'Reel scripts',
      summary:
          'A short, simple script for each ayat, with its source shown on screen.',
      statusNote: 'Reel scripts research pending',
    ),
    SocialChannelItem(
      title: 'Daily podcast',
      summary:
          'Listen to today\'s question and reflection on a walk or on the way to work.',
      statusNote: 'Podcast episodes research pending',
    ),
    SocialChannelItem(
      title: 'Weekly newsletter',
      summary:
          'The week\'s seven ayat in one calm email, for readers who like to catch up slowly.',
      statusNote: 'Newsletter text research pending',
    ),
  ];

  static const List<StarterGuideItem> newMuslimStarterGuide = [
    StarterGuideItem(
      title: 'Shahada meaning',
      summary:
          'The Shahada is a simple, honest promise from the heart: there is only One God, and Muhammad (peace be upon him) is His final messenger.',
      statusNote: 'Detailed rulings: Research pending',
    ),
    StarterGuideItem(
      title: 'First prayer steps overview',
      summary:
          'Muslims pause five times a day to thank God and ask for guidance. Start gently by learning one short chapter and standing calmly.',
      statusNote: 'Step-by-step guide: Research pending',
    ),
    StarterGuideItem(
      title: 'How to visit a mosque kindly',
      summary:
          'Wear clean, modest clothes, take off your shoes at the entrance rack, keep your phone on silent, and feel free to ask a greeter for help.',
      statusNote: 'Kind visit guide: Research pending',
    ),
  ];
}

class LearningProgramItem {
  const LearningProgramItem({
    required this.title,
    required this.summary,
    required this.statusNote,
  });

  final String title;
  final String summary;
  final String statusNote;
}

class StreetKitItem {
  const StreetKitItem({
    required this.title,
    required this.summary,
    required this.statusNote,
  });

  final String title;
  final String summary;
  final String statusNote;
}

class SocialChannelItem {
  const SocialChannelItem({
    required this.title,
    required this.summary,
    required this.statusNote,
  });

  final String title;
  final String summary;
  final String statusNote;
}

class StarterGuideItem {
  const StarterGuideItem({
    required this.title,
    required this.summary,
    required this.statusNote,
  });

  final String title;
  final String summary;
  final String statusNote;
}
