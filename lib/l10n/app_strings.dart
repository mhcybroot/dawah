/// Lightweight i18n-ready string registry.
///
/// English is the only checked language today. Bangla, Urdu, Hindi, and
/// Spanish are registered so the picker and storage are ready, but their
/// tables stay empty on purpose: ayat and tafsir translations are research
/// pending and must never be guessed. Until a table is filled from checked
/// sources, every lookup falls back to English.
class AppLanguageOption {
  const AppLanguageOption({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.isRightToLeft,
    required this.isReady,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final bool isRightToLeft;

  /// True only when checked translations exist for this language.
  final bool isReady;

  String get statusLabel =>
      isReady ? 'Ready' : 'Translation research pending';
}

abstract final class AppStrings {
  static String locale = 'en';

  static const List<AppLanguageOption> supportedLanguages = [
    AppLanguageOption(
      code: 'en',
      englishName: 'English',
      nativeName: 'English',
      isRightToLeft: false,
      isReady: true,
    ),
    AppLanguageOption(
      code: 'bn',
      englishName: 'Bangla',
      nativeName: 'বাংলা',
      isRightToLeft: false,
      isReady: false,
    ),
    AppLanguageOption(
      code: 'ur',
      englishName: 'Urdu',
      nativeName: 'اردو',
      isRightToLeft: true,
      isReady: false,
    ),
    AppLanguageOption(
      code: 'hi',
      englishName: 'Hindi',
      nativeName: 'हिन्दी',
      isRightToLeft: false,
      isReady: false,
    ),
    AppLanguageOption(
      code: 'es',
      englishName: 'Spanish',
      nativeName: 'Español',
      isRightToLeft: false,
      isReady: false,
    ),
  ];

  static bool isSupported(String code) =>
      supportedLanguages.any((language) => language.code == code);

  static AppLanguageOption optionFor(String code) {
    for (final language in supportedLanguages) {
      if (language.code == code) return language;
    }
    return supportedLanguages.first;
  }

  static void setLocale(String code) {
    locale = isSupported(code) ? code : 'en';
  }

  static String t(String key) =>
      _tables[locale]?[key] ?? _en[key] ?? key;

  static const Map<String, Map<String, String>> _tables = {
    'en': _en,
    // Research pending. Fill only from checked, cited translations.
    'bn': {},
    'ur': {},
    'hi': {},
    'es': {},
  };

  static const Map<String, String> _en = {
    'nav_home': 'Home',
    'nav_explore': 'Explore',
    'nav_archive': 'Archive',
    'nav_about': 'About',
    'nav_admin': 'Admin',
    'cta_start_reading': 'Start reading',
    'cta_browse_archive': 'Browse archive',
    'cta_explore_journeys': 'Guided journeys',
    'step_1': 'The Question',
    'step_2': 'The Ayat',
    'step_3': 'The Context',
    'step_4': 'Five Tafsirs',
    'step_5': 'Where They Agree and Differ',
    'step_6': 'What This Means For You',
    'step_7': 'Think About It',
    'lessons_title': 'Lessons from this Ayat',
    'report_error': 'Report an error',
    'ask_question': 'Ask a question',
    'settings_language': 'Language',
    'settings_language_note':
        'Ayat and tafsir translations are research pending. '
        'We will not guess them, so English stays until each '
        'translation is checked.',
  };
}
