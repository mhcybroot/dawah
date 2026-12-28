import 'app_strings.dart';
import 'curated_bn.dart';
import 'curated_es.dart';
import 'curated_hi.dart';
import 'curated_ur.dart';

/// Localized curated card bodies (feelings, duas, names meanings,
/// glossary, FAQ, courses, kit, guide, surah intros, journeys,
/// beginner path, entry headlines, topics) in Bangla, Urdu, Hindi
/// and Spanish. These are faithful translations of the English
/// curated text in curated_guides.dart. Ayat and hadith sources stay
/// named on every card. English remains the fallback for anything
/// not yet translated, never a guess.
abstract final class CuratedStrings {
  static const Map<String, Map<String, String>> _tables = {
    'bn': curatedBn,
    'ur': curatedUr,
    'hi': curatedHi,
    'es': curatedEs,
  };

  /// Translated curated string for [key], or [fallback] English.
  static String t(String key, String fallback) =>
      _tables[AppStrings.locale]?[key] ?? fallback;

  static int coverage(String code) => _tables[code]?.length ?? 0;

  static Set<String> keysFor(String code) =>
      _tables[code]?.keys.toSet() ?? const {};
}
