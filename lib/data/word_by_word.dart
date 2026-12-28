/// Word meanings checked against the Quranic Arabic Corpus
/// (corpus.quran.com word by word pages for 51:56 and 52:35).
abstract final class WordByWord {
  static const Map<String, List<({String arabic, String translit, String meaning, String root})>>
      bySlug = {
    '51-56': [
      (arabic: 'وَمَا', translit: 'wama', meaning: 'And not', root: ''),
      (arabic: 'خَلَقْتُ', translit: 'khalaqtu', meaning: 'I created', root: 'خ ل ق'),
      (arabic: 'الْجِنَّ', translit: 'al-jinna', meaning: 'the jinn', root: 'ج ن ن'),
      (arabic: 'وَالْإِنسَ', translit: 'wal-insa', meaning: 'and mankind', root: 'أ ن س'),
      (arabic: 'إِلَّا', translit: 'illa', meaning: 'except', root: ''),
      (arabic: 'لِيَعْبُدُونِ', translit: 'liya‘buduni', meaning: 'that they worship Me', root: 'ع ب د'),
    ],
    '52-35': [
      (arabic: 'أَمْ', translit: 'am', meaning: 'Or', root: ''),
      (arabic: 'خُلِقُوا', translit: 'khuliqu', meaning: 'they were created', root: 'خ ل ق'),
      (arabic: 'مِنْ', translit: 'min', meaning: 'from', root: ''),
      (arabic: 'غَيْرِ', translit: 'ghayri', meaning: 'without', root: 'غ ي ر'),
      (arabic: 'شَيْءٍ', translit: 'shay’in', meaning: 'anything', root: 'ش ي أ'),
      (arabic: 'أَمْ', translit: 'am', meaning: 'or', root: ''),
      (arabic: 'هُمُ', translit: 'humu', meaning: 'are they', root: ''),
      (arabic: 'الْخَالِقُونَ', translit: 'al-khaliquna', meaning: 'the creators', root: 'خ ل ق'),
    ],
  };
}
