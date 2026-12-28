import 'package:flutter_test/flutter_test.dart';
import 'package:why_are_we_here/l10n/app_strings.dart';

void main() {
  tearDown(() => AppStrings.setLocale('en'));
  test('interface coverage full for bn ur hi es', () {
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      expect(AppStrings.interfaceCoverage(code),
          AppStrings.interfaceKeyCount,
          reason: code);
      expect(AppStrings.optionFor(code).isReady, isTrue);
    }
  });
  test('ayat translations cited for both entries in four languages', () {
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      expect(AppStrings.ayatCoverage(code), 2, reason: code);
      AppStrings.setLocale(code);
      for (final slug in ['51-56', '52-35']) {
        final t = AppStrings.ayatTranslation(slug);
        expect(t, isNotNull);
        expect(t!.text, isNotEmpty);
        expect(t.source, contains('translation by'));
      }
      expect(AppStrings.t('nav_home'), isNot('Home'));
    }
  });
  test('unknown ayat falls back honestly to English entry', () {
    AppStrings.setLocale('bn');
    expect(AppStrings.ayatTranslation('96-1'), isNull);
    expect(AppStrings.t('english_fallback_note'), contains('ইংরেজিতে'));
  });
}
