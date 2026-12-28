import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:why_are_we_here/l10n/app_strings.dart';
import 'package:why_are_we_here/theme/app_theme.dart';

/// Bundled script font binaries, verified 28 Dec 2026 against the
/// files in the repo: real TrueType, family names match the
/// pubspec families, cmap coverage checked with fontTools.
/// Hind Siliguri carries 92 of the 128 Bengali block codepoints
/// and misses U+09F2 and U+09FC to U+09FE. Noto Sans Bengali
/// covers those four, so it must stay declared and in the
/// fallback chain or those glyphs paint as tofu.
/// Noto Nastaliq Urdu metrics are ascent 1.904em, descent
/// 0.596em, a 2.5em line, so any line height under 2.5 clips.
const _fonts = <String, ({int size, String sha256})>{
  'assets/fonts/HindSiliguri-Regular.ttf': (
    size: 250052,
    sha256:
        '45071a7da902a74877f432722f525d00502d61aef71fca4cab3da8a23156c33d',
  ),
  'assets/fonts/HindSiliguri-Bold.ttf': (
    size: 287660,
    sha256:
        'd135765781d1a4aebc7dd4a2af221427ec8689060121d8a48b19bca3eeb3977e',
  ),
  'assets/fonts/NotoNastaliqUrdu-Regular.ttf': (
    size: 527620,
    sha256:
        'b6f46e3874b4b72b46aaf6a7cbf57b38664755caafd0824f1172743df3b232cb',
  ),
  'assets/fonts/NotoNastaliqUrdu-Bold.ttf': (
    size: 528488,
    sha256:
        '436c780c80bebadeda9076051dfe5827a73c564a91326454916bd25d53fd95a1',
  ),
  'assets/fonts/NotoSansBengali-Regular.ttf': (
    size: 138780,
    sha256:
        '89e77fc7f35436abc4a972f60701c5f6684b6bfd23e4f73880d7da8132e5c2c9',
  ),
  'assets/fonts/NotoSansBengali-Bold.ttf': (
    size: 139192,
    sha256:
        'fffa71fbfe82996f030ac55f15f785c9f6b20f540c3e77ea532b065e850d8af4',
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => AppStrings.setLocale('en'));

  test('script font binaries are intact TrueType with known hashes',
      () async {
    for (final entry in _fonts.entries) {
      final data = await rootBundle.load(entry.key);
      final bytes = data.buffer.asUint8List();
      expect(bytes.length, entry.value.size, reason: entry.key);
      // TrueType magic 0x00010000, not a truncated or HTML file.
      expect(bytes.sublist(0, 4), [0, 1, 0, 0], reason: entry.key);
      expect(sha256.convert(bytes).toString(), entry.value.sha256,
          reason: entry.key);
    }
  });

  test('Bangla per-glyph fallback reaches Noto Sans Bengali', () {
    AppStrings.setLocale('bn');
    final style = AppTextStyles.body(16);
    expect(style.fontFamily, 'Hind Siliguri');
    final fallback = style.fontFamilyFallback!;
    expect(fallback, contains('Noto Sans Bengali'));
    expect(
      fallback.indexOf('Noto Sans Bengali'),
      greaterThan(fallback.indexOf('Hind Siliguri')),
    );
    expect(
      fallback.indexOf('Noto Sans Bengali'),
      lessThan(fallback.indexOf('Noto Sans Devanagari')),
    );
    final native = AppTextStyles.nativeScript('bn', 17, color: Colors.black);
    // Label face is Noto Sans Bengali explicitly, Hind fallback.
    expect(native.fontFamily, 'Noto Sans Bengali');
    expect(native.fontFamilyFallback, contains('Hind Siliguri'));
  });

  test('Urdu line heights clear the 2.5em Nastaliq metrics', () {
    AppStrings.setLocale('ur');
    expect(AppTextStyles.body(16, height: 1.2).height,
        greaterThanOrEqualTo(2.6));
    expect(AppTextStyles.display(54, height: 1.02).height,
        greaterThanOrEqualTo(2.6));
    expect(
      AppTextStyles.nativeScript('ur', 17, color: Colors.black).height,
      greaterThanOrEqualTo(2.6),
    );
    expect(AppTextStyles.arabic(20).fontFamilyFallback,
        contains('Noto Nastaliq Urdu'));
  });

  test('Bangla la and Urdu line actually paint glyphs', () async {
    for (final entry in {
      'Hind Siliguri': 'assets/fonts/HindSiliguri-Regular.ttf',
      'Noto Sans Bengali': 'assets/fonts/NotoSansBengali-Regular.ttf',
      'Noto Nastaliq Urdu': 'assets/fonts/NotoNastaliqUrdu-Regular.ttf',
    }.entries) {
      final loader = FontLoader(entry.key)
        ..addFont(rootBundle.load(entry.value));
      await loader.load();
    }
    Future<int> inkPixels(String text, TextStyle style,
        {TextDirection direction = TextDirection.ltr}) async {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
      )..layout();
      expect(painter.width, greaterThan(0), reason: text);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      painter.paint(canvas, Offset.zero);
      final image = await recorder
          .endRecording()
          .toImage(painter.width.ceil() + 2, painter.height.ceil() + 2);
      final bytes =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      var ink = 0;
      final rgba = bytes!.buffer.asUint8List();
      for (var i = 3; i < rgba.length; i += 4) {
        if (rgba[i] > 0) ink++;
      }
      return ink;
    }

    AppStrings.setLocale('bn');
    // লা, the conjunct-prone syllable, plus a rare glyph Hind
    // lacks so the fallback face has to paint it.
    expect(await inkPixels('লা বাংলা', AppTextStyles.body(32)),
        greaterThan(50));
    expect(await inkPixels('\u09F2', AppTextStyles.body(32)),
        greaterThan(0));
    // Render proof, Hind compared with Noto at the settings
    // label size and weight: both paint বাংলা, and the label
    // uses Noto Sans Bengali explicitly, Hind as fallback.
    for (final family in ['Hind Siliguri', 'Noto Sans Bengali']) {
      expect(
          await inkPixels(
              'বাংলা',
              TextStyle(
                  fontFamily: family,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.8)),
          greaterThan(50),
          reason: family);
    }
    AppStrings.setLocale('ur');
    // Urdu paints right to left, as its settings row is set.
    expect(
        await inkPixels('اردو', AppTextStyles.body(32),
            direction: TextDirection.rtl),
        greaterThan(50));
  });
}
