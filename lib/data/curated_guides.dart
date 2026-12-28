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
      subtitle: 'Looking for answers?',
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
      source: 'Quran 59:24',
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
      name: 'Ar-Rahman',
      arabic: 'الرحمن',
      meaning: 'The Entirely Merciful, whose mercy reaches all creation.',
      source: 'Quran 59:22',
      pending: false,
    ),
    (
      name: 'Ar-Rahim',
      arabic: 'الرحيم',
      meaning: 'The Especially Merciful to those who believe and turn to Him.',
      source: 'Quran 59:22',
      pending: false,
    ),
    (
      name: 'Al-Malik',
      arabic: 'الملك',
      meaning: 'The Sovereign, the King who owns and rules everything.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Quddus',
      arabic: 'القدوس',
      meaning: 'The Pure, free from every fault and shortcoming.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'As-Salam',
      arabic: 'السلام',
      meaning: 'The Perfection, free of defect and the source of peace.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Mu\'min',
      arabic: 'المؤمن',
      meaning: 'The Grantor of Security, who keeps His promise and never wrongs His servants.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Muhaymin',
      arabic: 'المهيمن',
      meaning: 'The Overseer, watching over and guarding all things.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Aziz',
      arabic: 'العزيز',
      meaning: 'The Exalted in Might, never overcome.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Jabbar',
      arabic: 'الجبار',
      meaning: 'The Compeller, whose will is always done.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Mutakabbir',
      arabic: 'المتكبر',
      meaning: 'The Superior, above all creation in greatness.',
      source: 'Quran 59:23',
      pending: false,
    ),
    (
      name: 'Al-Bari',
      arabic: 'البارئ',
      meaning: 'The Producer, who brings creation into being.',
      source: 'Quran 59:24',
      pending: false,
    ),
    (
      name: 'Al-Musawwir',
      arabic: 'المصور',
      meaning: 'The Fashioner, who gives everything its form.',
      source: 'Quran 59:24',
      pending: false,
    ),
    (
      name: 'Al-Hakim',
      arabic: 'الحكيم',
      meaning: 'The Wise, wise in all He does and commands.',
      source: 'Quran 59:24',
      pending: false,
    ),
    (
      name: 'Al-Hayy',
      arabic: 'الحي',
      meaning: 'The Ever-Living, whose life is perfect and never ends.',
      source: 'Quran 2:255',
      pending: false,
    ),
    (
      name: 'Al-Qayyum',
      arabic: 'القيوم',
      meaning: 'The Sustainer of all, who upholds everything while needing nothing.',
      source: 'Quran 2:255',
      pending: false,
    ),
    (
      name: 'Al-Aliyy',
      arabic: 'العلي',
      meaning: 'The Most High, exalted above all creation.',
      source: 'Quran 2:255',
      pending: false,
    ),
    (
      name: 'Al-Azim',
      arabic: 'العظيم',
      meaning: 'The Most Great, perfect in greatness and majesty.',
      source: 'Quran 2:255',
      pending: false,
    ),
    (
      name: 'Al-Awwal',
      arabic: 'الأول',
      meaning: 'The First, before whom there is nothing.',
      source: 'Quran 57:3',
      pending: false,
    ),
    (
      name: 'Al-Akhir',
      arabic: 'الآخر',
      meaning: 'The Last, after whom there is nothing.',
      source: 'Quran 57:3',
      pending: false,
    ),
    (
      name: 'Az-Zahir',
      arabic: 'الظاهر',
      meaning: 'The Manifest, above whom there is nothing, known by His signs.',
      source: 'Quran 57:3',
      pending: false,
    ),
    (
      name: 'Al-Batin',
      arabic: 'الباطن',
      meaning: 'The Hidden, below whom there is nothing, near yet unseen.',
      source: 'Quran 57:3',
      pending: false,
    ),
    (
      name: 'Al-Alim',
      arabic: 'العليم',
      meaning: 'The All-Knowing, who knows every thing.',
      source: 'Quran 57:3',
      pending: false,
    ),
    (
      name: 'Al-Ahad',
      arabic: 'الأحد',
      meaning: 'The One and Only, with no partner, peer or equal.',
      source: 'Quran 112:1',
      pending: false,
    ),
    (
      name: 'As-Samad',
      arabic: 'الصمد',
      meaning: 'The Eternal Refuge, needed by everyone, needing no one.',
      source: 'Quran 112:2',
      pending: false,
    ),
    (
      name: 'Al-Wahid',
      arabic: 'الواحد',
      meaning: 'The One, alone in His lordship, with no second beside Him.',
      source: 'Quran 38:65',
      pending: false,
    ),
    (
      name: 'Al-Qahhar',
      arabic: 'القهار',
      meaning: 'The Prevailing, whom nothing can resist or overcome.',
      source: 'Quran 38:65',
      pending: false,
    ),
    (
      name: 'Al-Ghaffar',
      arabic: 'الغفار',
      meaning: 'The Oft-Forgiving, who forgives again and again.',
      source: 'Quran 38:66',
      pending: false,
    ),
    (
      name: 'Al-Wahhab',
      arabic: 'الوهاب',
      meaning: 'The Bestower, who gives generously and asks nothing back.',
      source: 'Quran 38:9',
      pending: false,
    ),
    (
      name: 'Al-Fattah',
      arabic: 'الفتاح',
      meaning: 'The Opener and Judge, who opens closed doors and decides with truth.',
      source: 'Quran 34:26',
      pending: false,
    ),
    (
      name: 'Al-Wadud',
      arabic: 'الودود',
      meaning: 'The Most Loving, who loves His righteous servants.',
      source: 'Quran 85:14',
      pending: false,
    ),
    (
      name: 'Al-Majid',
      arabic: 'المجيد',
      meaning: 'The Most Glorious, perfect in honour and greatness.',
      source: 'Quran 85:15',
      pending: false,
    ),
    (
      name: 'Al-Karim',
      arabic: 'الكريم',
      meaning: 'The Most Generous, who gives without being asked.',
      source: 'Quran 82:6',
      pending: false,
    ),
    (
      name: 'Al-Akram',
      arabic: 'الأكرم',
      meaning: 'The Most Bountiful, the most generous of all.',
      source: 'Quran 96:3',
      pending: false,
    ),
    (
      name: 'Al-A\'la',
      arabic: 'الأعلى',
      meaning: 'The Most High, above everything in every way.',
      source: 'Quran 87:1',
      pending: false,
    ),
    (
      name: 'Al-Kabir',
      arabic: 'الكبير',
      meaning: 'The Most Great, greater than everything else.',
      source: 'Quran 22:62',
      pending: false,
    ),
    (
      name: 'Al-Hafiz',
      arabic: 'الحفيظ',
      meaning: 'The Guardian, who watches over and protects all things.',
      source: 'Quran 11:57',
      pending: false,
    ),
    (
      name: 'Ar-Raqib',
      arabic: 'الرقيب',
      meaning: 'The Watchful, from whom nothing is ever hidden.',
      source: 'Quran 33:52',
      pending: false,
    ),
    (
      name: 'Al-Ghafur',
      arabic: 'الغفور',
      meaning: 'The All-Forgiving, who forgives sins and covers faults.',
      source: 'Quran 2:173',
      pending: false,
    ),
    (
      name: 'Al-Halim',
      arabic: 'الحليم',
      meaning: 'The Forbearing, who does not hasten to punish.',
      source: 'Quran 2:225',
      pending: false,
    ),
    (
      name: 'Ash-Shakur',
      arabic: 'الشكور',
      meaning: 'The Most Appreciative, who rewards even a small good deed greatly.',
      source: 'Quran 35:30',
      pending: false,
    ),
    (
      name: 'As-Sami\'',
      arabic: 'السميع',
      meaning: 'The All-Hearing, who hears every prayer and every whisper.',
      source: 'Quran 2:127',
      pending: false,
    ),
    (
      name: 'Al-Baseer',
      arabic: 'البصير',
      meaning: 'The All-Seeing, from whose sight nothing is hidden.',
      source: 'Quran 42:11',
      pending: false,
    ),
    (
      name: 'Al-Lateef',
      arabic: 'اللطيف',
      meaning: 'The Subtle and Kind, who brings good in gentle, unseen ways.',
      source: 'Quran 67:14',
      pending: false,
    ),
    (
      name: 'Al-Khabeer',
      arabic: 'الخبير',
      meaning: 'The All-Aware, who knows the inner reality of all things.',
      source: 'Quran 67:14',
      pending: false,
    ),
    (
      name: 'Al-Haqq',
      arabic: 'الحق',
      meaning: 'The Truth, whose existence and promise are the ultimate truth.',
      source: 'Quran 22:6',
      pending: false,
    ),
    (
      name: 'Al-Wakeel',
      arabic: 'الوكيل',
      meaning: 'The Trustee, who suffices everyone who relies on Him.',
      source: 'Quran 3:173',
      pending: false,
    ),
    (
      name: 'Al-Qadeer',
      arabic: 'القدير',
      meaning: 'The All-Powerful, able to do all things.',
      source: 'Quran 2:20',
      pending: false,
    ),
    (
      name: 'Ar-Ra\'uf',
      arabic: 'الرؤوف',
      meaning: 'The Most Kind, full of pity and mercy for His servants.',
      source: 'Quran 2:143',
      pending: false,
    ),
    (
      name: 'Malik al-Mulk',
      arabic: 'مالك الملك',
      meaning: 'The Owner of all sovereignty, who gives and takes dominion as He wills.',
      source: 'Quran 3:26',
      pending: false,
    ),
    (
      name: 'Dhul-Jalali wal-Ikram',
      arabic: 'ذو الجلال والإكرام',
      meaning: 'The Lord of Majesty and Honor, full of greatness and generosity.',
      source: 'Quran 55:27',
      pending: false,
    ),
    (
      name: 'Al-Jami',
      arabic: 'الجامع',
      meaning: 'The Gatherer, who will gather all people on a Day about which there is no doubt.',
      source: 'Quran 3:9',
      pending: false,
    ),
    (
      name: 'Al-Ghaniyy',
      arabic: 'الغني',
      meaning: 'The Free of Need, rich beyond all need of creation.',
      source: 'Quran 2:263',
      pending: false,
    ),
    (
      name: 'Al-Hamid',
      arabic: 'الحميد',
      meaning: 'The Praiseworthy, worthy of all praise.',
      source: 'Quran 2:267',
      pending: false,
    ),
    (
      name: 'Al-Mubdi',
      arabic: 'المبدئ',
      meaning: 'The Originator, who begins creation.',
      source: 'Quran 85:13',
      pending: false,
    ),
    (
      name: 'Al-Mu\'id',
      arabic: 'المعيد',
      meaning: 'The Restorer, who repeats creation and brings it back.',
      source: 'Quran 85:13',
      pending: false,
    ),
    (
      name: 'Al-Muhyi',
      arabic: 'المحيي',
      meaning: 'The Giver of Life, who gives life to the dead earth and to whom He wills.',
      source: 'Quran 30:50',
      pending: false,
    ),
    (
      name: 'Al-Mumit',
      arabic: 'المميت',
      meaning: 'The Bringer of Death, who decrees death for every soul.',
      source: 'Quran 3:156',
      pending: false,
    ),
    (
      name: 'Al-Qabid',
      arabic: 'القابض',
      meaning: 'The Withholder, who restricts provision by His wisdom.',
      source: 'Quran 2:245',
      pending: false,
    ),
    (
      name: 'Al-Basit',
      arabic: 'الباسط',
      meaning: 'The Extender, who expands provision and mercy.',
      source: 'Quran 2:245',
      pending: false,
    ),
    (
      name: 'Al-Khafid',
      arabic: 'الخافض',
      meaning: 'The Abaser, who brings down arrogance and tyranny.',
      source: 'Quran 56:3',
      pending: false,
    ),
    (
      name: 'Ar-Rafi',
      arabic: 'الرافع',
      meaning: 'The Exalter, who raises in rank whom He wills.',
      source: 'Quran 40:15',
      pending: false,
    ),
    (
      name: 'Al-Mu\'izz',
      arabic: 'المعز',
      meaning: 'The Honourer, who gives honour to whom He wills.',
      source: 'Quran 3:26',
      pending: false,
    ),
    (
      name: 'Al-Mudhill',
      arabic: 'المذل',
      meaning: 'The Dishonourer, who humbles whom He wills.',
      source: 'Quran 3:26',
      pending: false,
    ),
    (
      name: 'Al-Hakam',
      arabic: 'الحكم',
      meaning: 'The Judge, perfect and just in judgment.',
      source: 'Quran 6:114',
      pending: false,
    ),
    (
      name: 'Al-Adl',
      arabic: 'العدل',
      meaning: 'The Just, whose command and judgment are justice.',
      source: 'Quran 16:90',
      pending: false,
    ),
    (
      name: 'Al-Muqit',
      arabic: 'المقيت',
      meaning: 'The Sustainer, who nourishes and watches over all.',
      source: 'Quran 4:85',
      pending: false,
    ),
    (
      name: 'Al-Hasib',
      arabic: 'الحسيب',
      meaning: 'The Reckoner, sufficient and exact in account.',
      source: 'Quran 33:39',
      pending: false,
    ),
    (
      name: 'Al-Jalil',
      arabic: 'الجليل',
      meaning: 'The Majestic, possessor of majesty and honour.',
      source: 'Quran 55:27',
      pending: false,
    ),
    (
      name: 'Al-Mujib',
      arabic: 'المجيب',
      meaning: 'The Responsive, near to those who call Him.',
      source: 'Quran 11:61',
      pending: false,
    ),
    (
      name: 'Al-Wasi',
      arabic: 'الواسع',
      meaning: 'The All-Encompassing, vast in knowledge and provision.',
      source: 'Quran 2:115',
      pending: false,
    ),
    (
      name: 'Al-Ba\'ith',
      arabic: 'الباعث',
      meaning: 'The Resurrector, who raises the dead for judgment.',
      source: 'Quran 22:7',
      pending: false,
    ),
    (
      name: 'Ash-Shahid',
      arabic: 'الشهيد',
      meaning: 'The Witness, witness over all things.',
      source: 'Quran 48:28',
      pending: false,
    ),
    (
      name: 'Al-Qawiyy',
      arabic: 'القوي',
      meaning: 'The Most Strong, perfect in strength.',
      source: 'Quran 42:19',
      pending: false,
    ),
    (
      name: 'Al-Waliyy',
      arabic: 'الولي',
      meaning: 'The Guardian, protecting friend of the believers.',
      source: 'Quran 42:28',
      pending: false,
    ),
    (
      name: 'Al-Muhsi',
      arabic: 'المحصي',
      meaning: 'The Appraiser, who counts and records all things.',
      source: 'Quran 72:28',
      pending: false,
    ),
    (
      name: 'Al-Qadir',
      arabic: 'القادر',
      meaning: 'The Capable, able to do all things.',
      source: 'Quran 36:81',
      pending: false,
    ),
    (
      name: 'Al-Muqtadir',
      arabic: 'المقتدر',
      meaning: 'The Powerful, perfect in power over all.',
      source: 'Quran 54:42',
      pending: false,
    ),
    (
      name: 'Al-Wali',
      arabic: 'الوالي',
      meaning: 'The Governor, protector and manager of all affairs.',
      source: 'Quran 13:11',
      pending: false,
    ),
    (
      name: 'Al-Muta\'ali',
      arabic: 'المتعالي',
      meaning: 'The Supremely Exalted, above all creation.',
      source: 'Quran 13:9',
      pending: false,
    ),
    (
      name: 'Al-Barr',
      arabic: 'البر',
      meaning: 'The Most Kind, abundant in goodness to His servants.',
      source: 'Quran 52:28',
      pending: false,
    ),
    (
      name: 'At-Tawwab',
      arabic: 'التواب',
      meaning: 'The Acceptor of Repentance, who turns to those who return.',
      source: 'Quran 49:12',
      pending: false,
    ),
    (
      name: 'Al-Muntaqim',
      arabic: 'المنتقم',
      meaning: 'The Avenger, who requites persistent wrongdoing.',
      source: 'Quran 32:22',
      pending: false,
    ),
    (
      name: 'Al-Afuww',
      arabic: 'العفو',
      meaning: 'The Pardoner, who pardons and erases sins.',
      source: 'Quran 22:60',
      pending: false,
    ),
    (
      name: 'Al-Muqsit',
      arabic: 'المقسط',
      meaning: 'The Equitable, who loves and establishes justice.',
      source: 'Quran 49:9',
      pending: false,
    ),
    (
      name: 'Al-Mughni',
      arabic: 'المغني',
      meaning: 'The Enricher, who enriches and makes independent.',
      source: 'Quran 53:48',
      pending: false,
    ),
    (
      name: 'Ad-Darr',
      arabic: 'الضار',
      meaning: 'The One who allows harm, and none removes it but Him.',
      source: 'Quran 6:17',
      pending: false,
    ),
    (
      name: 'An-Nafi\'',
      arabic: 'النافع',
      meaning: 'The Benefiter, and benefit comes only by His leave.',
      source: 'Quran 6:17',
      pending: false,
    ),
    (
      name: 'An-Nur',
      arabic: 'النور',
      meaning: 'The Light, Light of the heavens and the earth.',
      source: 'Quran 24:35',
      pending: false,
    ),
    (
      name: 'Al-Hadi',
      arabic: 'الهادي',
      meaning: 'The Guide, who guides to the truth.',
      source: 'Quran 25:31',
      pending: false,
    ),
    (
      name: 'Al-Badi\'',
      arabic: 'البديع',
      meaning: 'The Originator, Creator of the heavens and earth without precedent.',
      source: 'Quran 2:117',
      pending: false,
    ),
    (
      name: 'Al-Baqi',
      arabic: 'الباقي',
      meaning: 'The Everlasting, who remains when all else passes.',
      source: 'Quran 55:27',
      pending: false,
    ),
    (
      name: 'Al-Warith',
      arabic: 'الوارث',
      meaning: 'The Inheritor, who remains after all and inherits all.',
      source: 'Quran 21:89',
      pending: false,
    ),
    (
      name: 'Al-Musta\'an',
      arabic: 'المستعان',
      meaning: 'The One Sought for Help, help is sought from Him alone.',
      source: 'Quran 12:18',
      pending: false,
    ),
    (
      name: 'Al-Ghalib',
      arabic: 'الغالب',
      meaning: 'The Prevailing, predominant over His affair.',
      source: 'Quran 12:21',
      pending: false,
    ),
    (
      name: 'Al-Qahir',
      arabic: 'القاهر',
      meaning: 'The Subduer, irresistible above His servants.',
      source: 'Quran 6:18',
      pending: false,
    ),
    (
      name: 'Al-Fatir',
      arabic: 'الفاطر',
      meaning: 'The Originator of the heavens and the earth.',
      source: 'Quran 35:1',
      pending: false,
    ),
  ];

  static const List<({String title, String note, bool pending})> duas = [
    (
      title: 'Dua for Guidance & Clarity',
      note:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْهُدَى وَالتُّقَى وَالْعَفَافَ وَالْغِنَى\n'
          'Allahumma inni as’aluka al-huda, wat-tuqa, wal-‘afafa, wal-ghina.\n'
          'O Allah, I ask You for guidance, piety, chastity and self-sufficiency.\n'
          'Source: Sahih Muslim 2721, reported by Abdullah ibn Mas’ud.',
      pending: false,
    ),
    (
      title: 'Dua for Peace in Hard Times',
      note:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ\n'
          'Allahumma inni a’udhu bika minal-hammi wal-hazan, wal-‘ajzi wal-kasal, wal-bukhli wal-jubn, wa dala’id-dayni wa ghalabatir-rijal.\n'
          'O Allah, I seek refuge in You from worry and grief, from inability and laziness, from miserliness and cowardice, from the burden of debt and from being overpowered by men.\n'
          'Source: Sahih al-Bukhari 6369, reported by Anas ibn Malik.',
      pending: false,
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
    SurahIntro(
      surahNumber: 96,
      name: 'Al-Alaq',
      arabicName: 'العلق',
      meaning: 'The Clinging Clot',
      period: 'Early Meccan, first revelation 96:1-5',
      summary:
          'Begins with the command to read in the name of the Creator who taught by the pen, then warns against pride and self-sufficiency. Source: Quran 96:1-19; revelation order method in the archive note.',
    ),
    SurahIntro(
      surahNumber: 68,
      name: 'Al-Qalam',
      arabicName: 'القلم',
      meaning: 'The Pen',
      period: 'Early Meccan',
      summary:
          'Opens with an oath by the pen, defends the Prophet’s character, and tells of garden owners who withheld from the poor. Source: Quran 68:1-52.',
    ),
    SurahIntro(
      surahNumber: 73,
      name: 'Al-Muzzammil',
      arabicName: 'المزمل',
      meaning: 'The Enwrapped One',
      period: 'Early Meccan',
      summary:
          'Calls to night prayer and measured recitation, preparing the heart for a weighty word with patience. Source: Quran 73:1-20.',
    ),
    SurahIntro(
      surahNumber: 74,
      name: 'Al-Muddaththir',
      arabicName: 'المدثر',
      meaning: 'The Cloaked One',
      period: 'Early Meccan',
      summary:
          'The call to arise and warn, magnify the Lord, purify garments and shun idols, with patience for His sake. Source: Quran 74:1-56.',
    ),
    SurahIntro(
      surahNumber: 1,
      name: 'Al-Fatiha',
      arabicName: 'الفاتحة',
      meaning: 'The Opening',
      period: 'Meccan',
      summary:
          'Seven ayat of praise, mercy, worship, seeking help, and asking for guidance on the straight path. Source: Quran 1:1-7.',
    ),
  ];

  static const List<({int order, String surahRef, String name, String period, String note})>
      earlyRevelationSequence = [
    (
      order: 1,
      surahRef: 'Surah 96 (96:1)',
      name: 'Al-Alaq',
      period: 'Makkah (Early Meccan)',
      note: 'First revelation, Read in the name of your Lord. Introduction added above. Source: Quran 96:1-5.',
    ),
    (
      order: 2,
      surahRef: 'Surah 68',
      name: 'Al-Qalam',
      period: 'Makkah (Early Meccan)',
      note: 'Introduction added above. Daily ayat follow in revelation order.',
    ),
    (
      order: 3,
      surahRef: 'Surah 73',
      name: 'Al-Muzzammil',
      period: 'Makkah (Early Meccan)',
      note: 'Introduction added above. Daily ayat follow in revelation order.',
    ),
    (
      order: 4,
      surahRef: 'Surah 74',
      name: 'Al-Muddaththir',
      period: 'Makkah (Early Meccan)',
      note: 'Introduction added above. Daily ayat follow in revelation order.',
    ),
    (
      order: 5,
      surahRef: 'Surah 1',
      name: 'Al-Fatiha',
      period: 'Makkah (Early Meccan)',
      note: 'Introduction added above. Daily ayat follow in revelation order.',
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

  /// Learning path built only from ayat already cited in this app.
  /// No class date is promised until one is really scheduled.
  static const List<LearningProgramItem> learningPrograms = [
    LearningProgramItem(
      title: 'Beginner course',
      summary:
          'Lesson 1, purpose, Quran 51:56. Lesson 2, Creator, Quran 52:35. Then the 7 opening questions, one small lesson at a time, each with its ayat source shown.',
      statusNote: 'First 2 lessons ready with sources · Quran 51:56, 52:35',
    ),
    LearningProgramItem(
      title: 'Live classes',
      summary:
          'A place for class times, simple joining steps, and questions after class.',
      statusNote: 'No class scheduled yet · dates appear here only when real',
    ),
    LearningProgramItem(
      title: 'Certificates',
      summary:
          'A simple record naming the lessons finished and the ayat sources studied, for example Quran 51:56 and 52:35.',
      statusNote: 'Issued only for finished lessons, never sold',
    ),
    LearningProgramItem(
      title: 'Teacher dashboard',
      summary:
          'A web-only place for teachers to see lessons, learner questions, and progress.',
      statusNote: 'Admin web only · teachers see questions, never private notes',
    ),
  ];

  /// Street dawah kit. Every printed line carries its source.
  /// Guiding ayat: Quran 2:256, no compulsion in religion.
  static const List<StreetKitItem> streetDawahKit = [
    StreetKitItem(
      title: 'Printable pamphlets',
      summary:
          'Front: Why are we here? Back: Quran 51:56, I created jinn and mankind only to worship Me, with dawah.mhr.bd to read more. No pressure, Quran 2:256.',
      statusNote: 'Text ready with sources · Quran 51:56, 2:256',
    ),
    StreetKitItem(
      title: 'QR poster',
      summary:
          'Poster line: Who created you? Quran 52:35 asks, were they created by nothing, or were they the creators of themselves? Scan to read dawah.mhr.bd.',
      statusNote: 'Wording ready with source · Quran 52:35',
    ),
    StreetKitItem(
      title: 'QR campaign links',
      summary:
          'A separate link for each place, for example dawah.mhr.bd with a place code, so we learn which posters help people most. No personal data is collected from a scan.',
      statusNote: 'Place codes only · no personal tracking',
    ),
    StreetKitItem(
      title: 'Volunteer kit',
      summary:
          'Checklist: greet kindly, ask one question, listen fully, share one ayat with its source, offer the link, thank them. Never pressure, Quran 2:256.',
      statusNote: 'Guide ready · source Quran 2:256',
    ),
  ];

  /// Social sharing. One ayat a day, source always shown.
  /// Nothing is posted for an ayat before its research is done.
  static const List<SocialChannelItem> socialChannels = [
    SocialChannelItem(
      title: 'Social calendar',
      summary:
          'One post a day in revelation order after the 7 opening questions, so no ayat is skipped or repeated. First in sequence: Al-Alaq 96:1.',
      statusNote: 'Daily, about 9 PM Bangladesh time',
    ),
    SocialChannelItem(
      title: 'Reel scripts',
      summary:
          'Script shape: one question, the ayat with source on screen, two plain lines of meaning, one gentle closing question. Example source: Quran 52:35.',
      statusNote: 'Script shape ready · source on screen always',
    ),
    SocialChannelItem(
      title: 'Daily podcast',
      summary:
          'Listen to today\'s question, ayat and reflection. Episode 1: purpose of life, Quran 51:56. Episode 2: who created you, Quran 52:35.',
      statusNote: 'First 2 episodes outlined with sources',
    ),
    SocialChannelItem(
      title: 'Weekly newsletter',
      summary:
          'The week\'s seven ayat in one calm email, each with its source and a link to its page. Week 1 opens with Quran 51:56 and 52:35.',
      statusNote: 'Weekly · unsubscribe in every email',
    ),
  ];

  static const List<StarterGuideItem> newMuslimStarterGuide = [
    StarterGuideItem(
      title: 'Shahada meaning',
      summary:
          'The Shahada is a simple, honest promise from the heart: there is only One God, and Muhammad (peace be upon him) is His final messenger. Source: Quran 3:18 and 48:29.',
      statusNote: 'Sources: Quran 3:18, 48:29 · ask us anything',
    ),
    StarterGuideItem(
      title: 'First prayer steps overview',
      summary:
          'Muslims pause five times a day to thank God and ask for guidance, prayer is at fixed times, Quran 4:103. Start gently with Al-Fatiha, Quran 1:1-7, standing calmly.',
      statusNote: 'Sources: Quran 4:103, 1:1-7 · learn at your pace',
    ),
    StarterGuideItem(
      title: 'How to visit a mosque kindly',
      summary:
          'Wear clean, modest clothes, take off your shoes at the entrance rack, keep your phone on silent, and ask a greeter for help. You are a guest, sit and observe as long as you like.',
      statusNote: 'Guest guide ready · no pressure, Quran 2:256',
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
