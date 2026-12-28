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
}
