/// Lightweight i18n-ready string registry.
/// Future translations can swap lookup tables by locale code without touching UI code.
abstract final class AppStrings {
  static String locale = 'en';

  static String t(String key) => _en[key] ?? key;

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
  };
}
