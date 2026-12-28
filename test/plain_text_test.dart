import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Plain words rule: reader text uses simple punctuation only.
// Long dashes made sentences hard for a class 5 reader, and they
// crept back into seed text once, so this test guards the rule.
void main() {
  test('app, seed and docs text has no long dash', () {
    final roots = <String>['lib', 'assets', 'docs', 'web'];
    final bad = <String>[];
    void check(File file) {
      final text = file.readAsStringSync();
      if (text.contains('\u2014') || text.contains('\u2013')) {
        bad.add(file.path);
      }
    }

    for (final root in roots) {
      for (final item in Directory(root).listSync(recursive: true)) {
        if (item is File &&
            (item.path.endsWith('.dart') ||
                item.path.endsWith('.json') ||
                item.path.endsWith('.md') ||
                item.path.endsWith('.html'))) {
          check(item);
        }
      }
    }
    check(File('README.md'));
    expect(bad, isEmpty, reason: 'Long dash found in: ${bad.join(', ')}');
  });
  test('arabic font is preloaded so it never flashes as tofu', () {
    final html = File('web/index.html').readAsStringSync();
    expect(html, contains('NotoNaskhArabic-Regular.ttf'));
    expect(html, contains('NotoNaskhArabic-Bold.ttf'));
    expect(html, contains('rel="preload"'));
    // Mixed Arabic inside English text must fall back to the Arabic
    // font, never tofu boxes.
    final theme = File('lib/theme/app_theme.dart').readAsStringSync();
    expect('arabicFont,'.allMatches(theme).length, greaterThanOrEqualTo(2));
    final admin = File('lib/screens/admin/admin_editor_screen.dart').readAsStringSync();
    expect(admin, contains("'Surah Arabic name', width: 200, rtl: true"));
  });
  test('tafsir card shows localized summary, never raw English', () {
    final detail =
        File('lib/screens/ayat_detail_screen.dart').readAsStringSync();
    // The default card list must pass the localized summary in.
    expect(detail, contains('summary: _localizedTafsir('));
    // The card itself must not render the raw English summary, or
    // Bangla, Urdu, Hindi and Spanish readers get English cards
    // while the compare table shows their language.
    expect(detail, isNot(contains('tafsir.summary,')));
    expect(detail, contains("AppStrings.t('full_tafsir_label')"));
  });
  test('every bundled font is preloaded, no font flash', () {
    final html = File('web/index.html').readAsStringSync();
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final assets = RegExp(r'assets/fonts/[A-Za-z-]+\.ttf')
        .allMatches(pubspec)
        .map((m) => m.group(0)!)
        .toSet();
    expect(assets.length, greaterThanOrEqualTo(16));
    for (final asset in assets) {
      // Preloaded in the page head and warmed before first frame.
      expect(html, contains('assets/$asset'), reason: asset);
    }
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('_preloadFonts'));
    expect(main, contains('FontLoader'));
    for (final family in [
      'Noto Serif Display',
      'Noto Sans',
      'Noto Naskh Arabic',
      'Hind Siliguri',
      'Noto Sans Bengali',
      'Noto Sans Devanagari',
      'Noto Nastaliq Urdu',
    ]) {
      expect(main, contains(family), reason: family);
    }
    // No unbundled family in the fallback chain. CanvasKit has
    // no system fonts, so a system name in a fallback list only
    // sends it hunting for a download while words paint blank.
    final theme = File('lib/theme/app_theme.dart').readAsStringSync();
    for (final unbundled in [
      'Noto Serif Bengali',
      'Noto Serif Devanagari',
      "'Georgia'",
      "'Roboto'",
      "'Segoe UI'",
      "'Helvetica Neue'",
      "'Scheherazade New'",
      "'Traditional Arabic'",
      "'serif'",
      "'sans-serif'",
    ]) {
      expect(theme, isNot(contains(unbundled)), reason: unbundled);
    }
    // Preload is awaited with no timeout, so the first frame
    // cannot paint before a script font arrives.
    expect(main, isNot(contains('.timeout(')));
    expect(main, contains('await _preloadFonts()'));
  });

  test('entry photo contains, home card shows it, admin cards adapt', () {
    final common =
        File('lib/widgets/common_widgets.dart').readAsStringSync();
    // Square post photos carry baked words. Cover cropped the
    // headline off in the archive and ayat banner, so the photo
    // must contain on a deep green backdrop, never cover.
    expect(common, contains('fit: BoxFit.contain'));
    // Square frame, no letterbox bars beside square post photos.
    expect(common, contains('this.aspectRatio = 1'));
    expect(common, contains('this.maxWidth = 380'));
    final detail2 = File('lib/screens/ayat_detail_screen.dart').readAsStringSync();
    expect(detail2, contains('maxWidth: 180'));
    expect(common, isNot(contains('fit: BoxFit.cover')));
    final home = File('lib/screens/home_screen.dart').readAsStringSync();
    expect(home, contains('EntryPhoto('));
    // Admin cards were fixed cream while labels turned ivory in
    // dark mode, cream on cream. No fixed light surface or ink
    // may return to the admin screens.
    for (final path in [
      'lib/screens/admin/admin_editor_screen.dart',
      'lib/screens/admin/admin_ops_panel.dart',
      'lib/screens/admin/admin_gate_screen.dart',
    ]) {
      final admin = File(path).readAsStringSync();
      expect(admin, isNot(contains('color: AppColors.surface,')),
          reason: path);
      expect(admin, isNot(contains('color: AppColors.ivory,')),
          reason: path);
      expect(admin, isNot(contains('color: AppColors.ink')),
          reason: path);
      expect(admin, contains('adaptiveSurface(context)'), reason: path);
    }
  });
  test('admin has no blank tail or beige slabs', () {
    final editor =
        File('lib/screens/admin/admin_editor_screen.dart').readAsStringSync();
    // The save bar sits below the scroll view, so a tall spacer
    // before the footer only left a blank tail under the form.
    expect(editor, isNot(contains('SizedBox(height: 120)')));
    final ops =
        File('lib/screens/admin/admin_ops_panel.dart').readAsStringSync();
    expect(ops, isNot(contains('adaptiveWarm')));
    final theme = File('lib/theme/app_theme.dart').readAsStringSync();
    expect(theme, isNot(contains('backgroundColor: AppColors.ivoryWarm')));
    // Cards are clean white on ivory, not beige slabs.
    expect(theme, contains('surface = Color(0xFFFFFFFF)'));
  });
  test('explore stack can fold again, no beige pills', () {
    final explore =
        File('lib/screens/explore_screen.dart').readAsStringSync();
    expect(explore, contains("Key('explore-show-fewer')"));
    expect(explore, contains("Key('explore-show-fewer-top')"));
    // Both fold controls scroll with the page. A sticky bar kept
    // reading as covering the first dua card, so it stays removed.
    expect(explore, isNot(contains("Key('explore-show-fewer-bar')")));
    expect(explore, isNot(contains('Positioned(')));
    expect(explore, contains("Key('explore-show-more')"));
  });
  test('ayat headline is not repeated in step 1', () {
    final detail =
        File('lib/screens/ayat_detail_screen.dart').readAsStringSync();
    // Hero plus share text. Step 1 must not repeat it a third time.
    final uses = r'entry.${entry.slug}.headline'.allMatches(detail).length;
    expect(uses, 2, reason: 'headline in hero and share text only');
  });
}
