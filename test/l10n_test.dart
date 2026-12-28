import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:why_are_we_here/l10n/app_strings.dart';
import 'package:why_are_we_here/l10n/curated_strings.dart';
import 'package:why_are_we_here/theme/app_theme.dart';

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
  test('collection labels follow language, stored keys stay English', () {
    const expected = {
      'bn': ['পছন্দের', 'আবার পড়ব', 'বন্ধুদের সঙ্গে ভাগ করব'],
      'ur': ['پسندیدہ', 'دوبارہ پڑھیں', 'دوستوں کے ساتھ بانٹیں'],
      'hi': ['पसंदीदा', 'फिर से पढ़ें', 'दोस्तों के साथ साझा करें'],
      'es': ['Favoritos', 'Para volver a leer', 'Compartir con amigos'],
    };
    const keys = ['Favorites', 'To Revisit', 'Share with Friends'];
    expected.forEach((code, labels) {
      AppStrings.setLocale(code);
      for (var i = 0; i < keys.length; i++) {
        expect(AppStrings.collectionLabel(keys[i]), labels[i],
            reason: '$code ${keys[i]}');
      }
      expect(AppStrings.collectionLabel('My own list'), 'My own list');
    });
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
  test('hero and step body copy translated in four languages', () {
    const keys = [
      'hero_title', 'hero_body', 'journey_heading', 'journey_body',
      'overview_step_1_body', 'overview_step_7_body', 'step_short_4',
      'tafsir_intro', 'lessons_intro', 'related_empty',
    ];
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      AppStrings.setLocale(code);
      for (final key in keys) {
        expect(AppStrings.t(key), isNot(key), reason: '$code $key');
      }
      expect(AppStrings.t('hero_title'), isNot('Why Are We Here?'));
      expect(
        AppStrings.t('journey_body', {'opening': 7, 'firstRef': 'Al-Alaq 96:1'}),
        contains('Al-Alaq 96:1'),
      );
      expect(AppStrings.t('journey_body'), contains('{opening}'));
    }
  });
  test('Urdu is RTL and Hindi line height cannot clip matras', () {
    AppStrings.setLocale('ur');
    expect(AppStrings.isRtl, isTrue);
    expect(AppTextStyles.body(16, height: 1.2).height, greaterThanOrEqualTo(2.5));
    expect(AppTextStyles.display(54, height: 1.02).height, greaterThanOrEqualTo(2.3));
    AppStrings.setLocale('hi');
    expect(AppStrings.isRtl, isFalse);
    expect(AppTextStyles.body(16, height: 1.2).height, greaterThanOrEqualTo(1.75));
    expect(AppTextStyles.display(54, height: 1.02).height, greaterThanOrEqualTo(1.38));
    expect(AppTextStyles.display(54, letterSpacing: -1).letterSpacing, 0);
    expect(
      AppTextStyles.body(16).fontFamilyFallback,
      contains('Noto Sans Devanagari'),
    );
  });
  test('all pages headings body and Urdu punctuation', () {
    const keys = [
      'archive_title', 'archive_how_body', 'about_title', 'about_body_1',
      'about_tafsir_title', 'about_tafsir_body', 'explore_answers_title',
      'explore_feelings_body', 'report_title', 'sign_language_body',
      'skip_now', 'you_read_this',
    ];
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      AppStrings.setLocale(code);
      for (final key in keys) {
        expect(AppStrings.t(key), isNot(key), reason: '$code $key');
      }
    }
    AppStrings.setLocale('ur');
    expect(AppStrings.ayatTranslation('51-56')!.text, endsWith('۔'));
    expect(AppStrings.ayatTranslation('52-35')!.text, endsWith('؟'));
    expect(AppStrings.t('ayat_count', {'count': 2}), contains('2'));
  });
  test('explore headings chips cards settings translated', () {
    const keys = [
      'explore_hero_title', 'chip_feelings', 'chip_duas', 'duas_body',
      'answers_refs_title', 'names_heading', 'quiz_q1', 'gratitude_label',
      'opening7_title', 'ask_label', 'settings_help_title', 'offline_title',
      'card_read_steps', 'surah_word', 'topic_purpose', 'order_opening',
    ];
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      AppStrings.setLocale(code);
      for (final key in keys) {
        expect(AppStrings.t(key), isNot(key), reason: '$code $key');
      }
      expect(AppStrings.t('explore_hero_title'),
          isNot('Start with your curiosity'));
      expect(AppStrings.topicLabel('Purpose of Life'),
          isNot('Purpose of Life'));
      expect(AppStrings.t('names_note', {'count': 50}), contains('50'));
    }
  });
  test('unknown ayat falls back honestly to English entry', () {
    AppStrings.setLocale('bn');
    expect(AppStrings.ayatTranslation('96-1'), isNull);
    expect(AppStrings.t('english_fallback_note'), contains('ইংরেজিতে'));
  });
  test('curated card bodies localized in four languages', () {
    final bnKeys = CuratedStrings.keysFor('bn');
    expect(bnKeys.length, 296);
    for (final code in ['ur', 'hi', 'es']) {
      expect(CuratedStrings.coverage(code), 296, reason: code);
      expect(CuratedStrings.keysFor(code), bnKeys, reason: code);
    }
    for (final code in ['bn', 'ur', 'hi', 'es']) {
      AppStrings.setLocale(code);
      for (final key in [
        'feeling.anxious.label', 'feeling.anxious.reflection',
        'dua.0.title', 'dua.0.meaning', 'name.Al-Khaliq',
        'name.Al-Fatir', 'glossary.0.meaning', 'faq.0.q',
        'course.0.summary', 'kit.0.summary', 'guide.0.summary',
        'surah.51.summary', 'journey.purpose-of-life.title',
        'beginner.1.question', 'entry.51-56.headline',
        'misc.0.a', 'hadith.text',
        'entry.51-56.hook', 'entry.51-56.context',
        'entry.51-56.tafsir.0', 'entry.51-56.tafsir.4',
        'entry.51-56.reflection.2', 'entry.51-56.lesson.3',
        'entry.51-56.closing', 'entry.52-35.hook',
        'entry.52-35.reason', 'entry.52-35.tafsir.3',
        'entry.52-35.agree.1', 'entry.52-35.differ.1',
        'entry.52-35.lesson.0', 'entry.52-35.meta',
      ]) {
        expect(CuratedStrings.t(key, 'ENGLISH_FALLBACK'),
            isNot('ENGLISH_FALLBACK'), reason: '$code $key');
      }
      expect(AppStrings.topicLabel('Worship & Meaning'),
          isNot('Worship & Meaning'));
      expect(AppStrings.topicLabel('Free Will'), isNot('Free Will'));
      expect(AppStrings.topicLabel('Existence & Reason'),
          isNot('Existence & Reason'));
      final nav = AppStrings.t('nav_this_page', {'label': 'X'});
      expect(nav, contains('X · '), reason: code);
      expect(nav, isNot(contains('X,')), reason: code);
      expect(nav, isNot(contains('X،')), reason: code);
    }
  });

  test('no replacement character in any language strings', () {
    // Scan every interface and curated value in all five
    // languages. Hindi once showed replacement boxes on the
    // live site; the strings were clean and the font chain was
    // at fault, so this guards the strings and the face tests
    // below guard the rendering.
    for (final code in ['en', 'bn', 'ur', 'hi', 'es']) {
      for (final value in AppStrings.allValuesFor(code)) {
        expect(value, isNot(contains('\uFFFD')), reason: '$code: $value');
      }
      for (final value in CuratedStrings.allValuesFor(code)) {
        expect(value, isNot(contains('\uFFFD')), reason: '$code: $value');
      }
    }
    // Hindi ayat text is the cited Azizul Haq al-Umari wording,
    // checked against Quran.com translation 122, not retyped
    // from a broken copy.
    AppStrings.setLocale('hi');
    expect(AppStrings.ayatTranslation('51-56')!.text,
        contains('इबादत'));
    expect(AppStrings.ayatTranslation('51-56')!.source,
        contains('Azizul Haq'));
  });

  test('script face is first for bn hi ur body and display', () {
    const faces = {
      'bn': 'Hind Siliguri',
      'hi': 'Noto Sans Devanagari',
      'ur': 'Noto Nastaliq Urdu',
    };
    faces.forEach((code, face) {
      AppStrings.setLocale(code);
      expect(AppTextStyles.body(16).fontFamily, face, reason: code);
      expect(AppTextStyles.display(30).fontFamily, face, reason: code);
      // Bundled script faces are 400 and 700 only.
      expect(AppTextStyles.body(16, weight: FontWeight.w600).fontWeight,
          FontWeight.w700, reason: code);
      expect(AppTextStyles.body(16, weight: FontWeight.w500).fontWeight,
          FontWeight.w400, reason: code);
      final theme = buildAppTheme();
      expect(theme.textTheme.bodyMedium?.fontFamily, face, reason: code);
      expect(theme.textTheme.bodyMedium?.fontFamilyFallback,
          contains('Noto Sans Devanagari'), reason: code);
      final dark = buildAppDarkTheme();
      expect(dark.textTheme.titleMedium?.fontFamily, face, reason: code);
    });
    AppStrings.setLocale('en');
    expect(AppTextStyles.body(16).fontFamily, 'Noto Sans');
    expect(AppTextStyles.display(30).fontFamily, 'Noto Serif Display');
  });

  test('native script rows use own face, Urdu line cannot clip', () {
    // Bangla label is set explicitly in Noto Sans Bengali,
    // compared against Hind Siliguri at label size. Hind stays
    // the Bangla body face and the label fallback, and the
    // label is never reached through the Devanagari fallback,
    // or বাংলা reads as Hindi system fallback on the sheet.
    final bn = AppTextStyles.nativeScript('bn', 17, color: AppColors.ink);
    expect(bn.fontFamily, 'Noto Sans Bengali');
    expect(bn.fontFamilyFallback, contains('Hind Siliguri'));
    final fallback = AppTextStyles.body(16).fontFamilyFallback!;
    expect(fallback.indexOf('Hind Siliguri'),
        lessThan(fallback.indexOf('Noto Sans Devanagari')));
    // Nastaliq natural line height is 2.50em (ascent 1904 plus
    // descent 596 at 1000 upm). Anything under that clips اردو.
    final ur = AppTextStyles.nativeScript('ur', 17, color: AppColors.ink);
    expect(ur.fontFamily, 'Noto Nastaliq Urdu');
    expect(ur.height, greaterThanOrEqualTo(2.6));
  });
}
