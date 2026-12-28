import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:why_are_we_here/main.dart';
import 'package:why_are_we_here/repositories/ayat_repository.dart';
import 'package:why_are_we_here/repositories/reader_state_repository.dart';
import 'package:why_are_we_here/state/app_controller.dart';
import 'package:why_are_we_here/screens/admin/admin_editor_screen.dart';
import 'package:why_are_we_here/screens/admin/admin_gate_screen.dart';
import 'package:why_are_we_here/screens/app_shell.dart';
import 'package:why_are_we_here/theme/app_theme.dart';
import 'package:why_are_we_here/l10n/app_strings.dart';

void main() {
  // Bounded waiting only. pumpAndSettle can hang for minutes when a
  // loading spinner or a slow network answer keeps frames coming.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({'dawah_onboarding_seen_v1': true});
  });

  test('Seed repository loads exactly 51:56 and 52:35 with honest tafsir status and lessons', () async {
    final repo = SeedAyatRepository();
    final entries = await repo.fetchEntries();

    expect(entries.length, 2);
    expect(entries[0].slug, '51-56');
    expect(entries[1].slug, '52-35');
    expect(entries.where((e) => e.isPublished).length, 1);
    expect(entries.where((e) => e.isApprovedDraft).length, 1);

    // Both entries must carry 5 tafsirs and 3-5 grounded lessons.
    for (final entry in entries) {
      expect(entry.step4Tafsirs.length, 5);
      expect(entry.lessons.length, inInclusiveRange(3, 5));
      expect(entry.revelationOrder, isNull); // Thematic opening posts
    }

    // 52:35 Maariful Quran is checked and complete, full text embedded.
    final maariful5235 = entries[1]
        .step4Tafsirs
        .firstWhere((t) => t.name == 'Maariful Quran');
    expect(maariful5235.isVerified, isTrue);
    expect(maariful5235.summary, contains('Full tafsir meaning text'));
    expect(maariful5235.summary, contains('Source mentioned'));
    for (final tafsir in entries[1].step4Tafsirs) {
      expect(tafsir.summary, contains('Summary:'), reason: tafsir.name);
      expect(tafsir.summary, contains('Full tafsir meaning text'),
          reason: tafsir.name);
      expect(tafsir.summary, contains('Source mentioned'),
          reason: tafsir.name);
    }
  });

  test('Offline cache saves ayat and loads them back with no internet', () async {
    final entries = await SeedAyatRepository().fetchEntries();
    final readerRepo = ReaderStateRepository();
    await readerRepo.saveOfflineCache(entries);
    final snapshot = await readerRepo.load();
    expect(snapshot.cachedEntries.map((e) => e.slug),
        containsAll(['51-56', '52-35']));
    expect(snapshot.cachedEntries.where((e) => e.isPublished).length, 1);
  });

  testWidgets('Home, Explore, Archive, Ayat 7-step detail, and About render cleanly', (tester) async {
    final controller = AppController();
    // Real asset loading must run outside the fake test clock,
    // otherwise this wait never finishes.
    await tester.runAsync(() => controller.initialize());

    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);

    // Home leads with the question, not an emptiness count.
    expect(find.text('Why Are We Here?'), findsWidgets);
    expect(find.textContaining('In order of revelation', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('skipping none'), findsOneWidget);
    expect(find.textContaining('dawah@mhr.bd'), findsOneWidget);
    // Public top bar carries no Admin entry and no Settings word,
    // settings is one small icon button with a tooltip.
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.byKey(const Key('home-settings-button')), findsOneWidget);

    // Navigate to Explore (Beginner Path, Guided Journeys, Glossary, Q&A).
    await tester.tap(find.text('Explore').first);
    await settle(tester);
    // Long sections stay collapsed until asked, then all appear.
    expect(find.byKey(const Key('explore-show-more')), findsOneWidget);
    expect(find.text('The 7 opening questions before Al-Alaq 96:1'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('explore-show-more')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('explore-show-more')));
    await settle(tester);
    expect(find.text('The 7 opening questions before Al-Alaq 96:1'), findsOneWidget);
    // Show fewer is nonsticky at the top of the expanded stack
    // and again at the bottom. No reserved or floating bar may
    // cover dua Arabic or card text while scrolling.
    expect(find.byKey(const Key('explore-show-fewer-top')), findsOneWidget);
    expect(find.byKey(const Key('explore-show-fewer')), findsOneWidget);
    expect(find.byKey(const Key('explore-show-fewer-bar')), findsNothing);
    expect(find.ancestor(
        of: find.byKey(const Key('explore-show-fewer-top')),
        matching: find.byType(SingleChildScrollView)), findsOneWidget);
    expect(find.ancestor(
        of: find.byKey(const Key('explore-show-fewer')),
        matching: find.byType(SingleChildScrollView)), findsOneWidget);
    expect(find.ancestor(
        of: find.byKey(const Key('explore-show-fewer-top')),
        matching: find.byType(Positioned)), findsNothing);
    final exploreScroll = tester.widget<SingleChildScrollView>(
        find.byKey(const Key('explore-scroll')));
    expect(exploreScroll.padding, isNull);
    // Duas are a visible named section near the top of Explore,
    // with both cited duas, not buried under another heading.
    expect(find.byKey(const Key('explore-duas-section')), findsOneWidget);
    expect(find.text('Duas you can say today'), findsOneWidget);
    expect(find.text('Dua for Guidance & Clarity'), findsOneWidget);
    expect(find.text('Dua for Peace in Hard Times'), findsOneWidget);
    // Navigation is a real named route, so the browser URL updates.
    final exploreRoute =
        ModalRoute.of(tester.element(find.byType(AppShell).last));
    expect(exploreRoute?.settings.name, '/explore');

    // Navigate to Archive via bottom/top nav.
    await tester.tap(find.text('Archive').first);
    await settle(tester);
    expect(find.text('2 ayat'), findsOneWidget);

    // Search filters to 52:35.
    await tester.enterText(find.byType(TextField), 'At-Tur');
    await settle(tester);
    expect(find.text('1 ayat'), findsOneWidget);

    // Open 52:35 detail page and verify 7 steps + Lessons + verified tafsirs.
    await tester.ensureVisible(find.text('Read in 7 easy steps').first);
    await settle(tester);
    await tester.tap(find.text('Read in 7 easy steps').first);
    await settle(tester);
    // Photo row lower right is filled with the facts panel,
    // stretched to the bottom of the info column.
    expect(find.byKey(const Key('ayat-photo-facts')), findsOneWidget);
    expect(
        tester.getRect(find.byKey(const Key('ayat-photo-facts'))).bottom,
        closeTo(
            tester.getRect(find.byKey(const Key('ayat-photo-info'))).bottom, 2));
    expect(find.text('The Question'), findsOneWidget);
    expect(find.text('The Ayat'), findsOneWidget);
    expect(find.text('The Context'), findsOneWidget);
    expect(find.text('Five Tafsirs'), findsOneWidget);
    expect(find.text('Where They Agree and Differ'), findsOneWidget);
    expect(find.text('What This Means For You'), findsOneWidget);
    expect(find.text('Lessons from this Ayat'), findsOneWidget);
    expect(find.text('Think About It'), findsOneWidget);
    expect(find.text('Open source'), findsWidgets);

    // Word by word Arabic is dark on the ivory card, never ivory on ivory.
    await tester.ensureVisible(find.text('Word by word').first);
    await settle(tester);
    await tester.tap(find.text('Word by word').first);
    await settle(tester);
    final wordArabic = tester.widget<Text>(find.text('خُلِقُوا'));
    expect(wordArabic.style?.color, AppColors.pine900);
    expect(find.text('Word by word'), findsWidgets);
    // Toggle back and forth, it must never look dead.
    await tester.ensureVisible(find.byKey(const Key('ayat-view-tab-0')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('ayat-view-tab-0')));
    await settle(tester);
    expect(find.text('Word by word'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('ayat-view-tab-2')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('ayat-view-tab-2')));
    await settle(tester);
    expect(find.text('Word by word'), findsWidgets);

    // Audio player is present with a real Play button and speed controls.
    expect(find.byKey(const Key('ayat-audio-play')), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    // Audio progress bar with plain time on both sides.
    expect(find.byKey(const Key('ayat-audio-progress')), findsOneWidget);
    expect(find.text('0:00'), findsWidgets);
    expect(find.textContaining('verified link pending'), findsNothing);

    // Compare table rows wrap to full height, text is not cut off.
    await tester.ensureVisible(find.text('Compare View'));
    await settle(tester);
    await tester.tap(find.text('Compare View'));
    await settle(tester);
    expect(find.byKey(const Key('tafsir-compare-table')), findsOneWidget);
    expect(find.text('Core Summary & Citation'), findsOneWidget);
    final summaryFinder = find.textContaining('Full tafsir meaning text');
    expect(summaryFinder, findsWidgets);
    expect(tester.getSize(summaryFinder.first).height, greaterThan(60));

    // Toggle bookmark & mark read.
    await tester.ensureVisible(find.text('Save').first);
    await settle(tester);
    await tester.tap(find.text('Save').first);
    await settle(tester);
    expect(controller.bookmarkedSlugs.contains('52-35'), isTrue);

    // About screen renders 17-year journey.
    await tester.tap(find.text('About').first);
    await settle(tester);
    expect(find.text('A 17-year journey, one ayat a day'), findsOneWidget);
    expect(find.text('17 years'), findsOneWidget);
  });

  testWidgets('Home and ayat page hold together at the biggest text size',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final controller = AppController();
    // Real asset loading must run outside the fake test clock,
    // otherwise this wait never finishes.
    await tester.runAsync(() => controller.initialize());
    final errors = <FlutterErrorDetails>[];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = oldOnError);
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    // Bounded pumps, never pumpAndSettle, so a loading spinner or a
    // slow network answer can never hang this test.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    FlutterError.onError = oldOnError;

    // No overflow error, and the first clear action is still there.
    for (final details in errors) {
      debugPrint('OVERFLOW WHERE: ${details.context}');
      debugPrint(details.toString());
    }
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
    expect(find.text('Start reading'), findsOneWidget);

    await tester.ensureVisible(find.text('Start reading'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Start reading'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Ayat page at large text: step words and reading choices visible.
    expect(tester.takeException(), isNull);
    expect(find.text('The Question'), findsOneWidget);
    expect(find.text('Arabic + translation'), findsOneWidget);
    expect(find.text('Word by word'), findsWidgets);
  });

  test('Deep green and ivory text colours pass WCAG AA contrast', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final hi = la > lb ? la : lb;
      final lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    // Normal text pairs, all must clear 4.5 to 1.
    expect(ratio(AppColors.inkMuted, AppColors.ivory), greaterThan(4.5));
    expect(ratio(AppColors.sage600, AppColors.ivory), greaterThan(4.5));
    expect(ratio(AppColors.sage700, AppColors.surface), greaterThan(4.5));
    expect(ratio(AppColors.onPine, AppColors.pine950), greaterThan(7));
    expect(ratio(AppColors.onPineMuted, AppColors.pine950), greaterThan(4.5));
    expect(ratio(AppColors.sage300, AppColors.pine950), greaterThan(4.5));
    expect(ratio(AppColors.pendingInk, AppColors.pendingBg), greaterThan(4.5));
    // Card borders are non-text, they must clear 3 to 1 on ivory.
    expect(ratio(AppColors.border, AppColors.ivory), greaterThan(3));
    // Collection buttons sit on a card. Their fill and border must
    // separate from that card, and the label must clear AA on the
    // fill, in light and dark, selected and unselected.
    expect(ratio(AppColors.ink, AppColors.ivoryWarm), greaterThan(4.5));
    expect(ratio(AppColors.onPine, AppColors.pine900), greaterThan(4.5));
    expect(ratio(AppColors.sage700, AppColors.surface), greaterThan(3));
    expect(ratio(AppColors.onPine, AppColors.pine800), greaterThan(4.5));
    expect(ratio(AppColors.pine950, AppColors.sage300), greaterThan(4.5));
    expect(
        ratio(AppColors.sage400, const Color(0xFF0E3528)), greaterThan(3));
    // Active nav pill is solid sage, never a faint tint, with deep
    // green icon and text on it in both modes.
    expect(ratio(AppColors.sage300, AppColors.pine950), greaterThan(4.5));
    expect(ratio(AppColors.pine950, AppColors.sage300), greaterThan(4.5));
    for (final theme in [buildAppTheme(), buildAppDarkTheme()]) {
      expect(theme.navigationBarTheme.indicatorColor, AppColors.sage300);
      final icon = theme.navigationBarTheme.iconTheme!
          .resolve({WidgetState.selected});
      expect(icon!.color, AppColors.pine950);
    }
    for (final theme in [buildAppTheme(), buildAppDarkTheme()]) {
      final chip = theme.chipTheme;
      expect(chip.backgroundColor, isNot(chip.selectedColor));
      expect(chip.side!.width, greaterThanOrEqualTo(1.4));
    }
  });

  test('Keyboard focus ring is clear on buttons, light and dark', () {
    for (final theme in [buildAppTheme(), buildAppDarkTheme()]) {
      final styles = [
        theme.filledButtonTheme.style,
        theme.elevatedButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
        theme.iconButtonTheme.style,
      ];
      for (final style in styles) {
        final focused =
            style?.side?.resolve({WidgetState.focused});
        expect(focused, isNotNull);
        expect(focused!.width, greaterThanOrEqualTo(2.5));
      }
      // Outlined buttons keep a resting outline when not focused.
      final resting =
          theme.outlinedButtonTheme.style?.side?.resolve({});
      expect(resting, isNotNull);
    }
  });

  test('Switch on and off look clearly different, light and dark', () {
    for (final theme in [buildAppTheme(), buildAppDarkTheme()]) {
      final sw = theme.switchTheme;
      final onTrack = sw.trackColor!.resolve({WidgetState.selected});
      final offTrack = sw.trackColor!.resolve({});
      expect(onTrack, isNot(offTrack));
      final onThumb = sw.thumbColor!.resolve({WidgetState.selected});
      final offThumb = sw.thumbColor!.resolve({});
      expect(onThumb, isNot(offThumb));
      // A check mark when on and a cross when off, never colour alone.
      final onIcon = sw.thumbIcon!.resolve({WidgetState.selected});
      final offIcon = sw.thumbIcon!.resolve({});
      expect(onIcon!.icon, Icons.check_rounded);
      expect(offIcon!.icon, Icons.close_rounded);
      expect(sw.trackOutlineWidth!.resolve({}), greaterThanOrEqualTo(1.5));
    }
  });

  testWidgets('Explore, Archive and About hold at the biggest text size',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    final errors = <FlutterErrorDetails>[];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = oldOnError);
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    errors.clear();

    Future<void> openAndCheck(String label, String heading) async {
      await tester.tap(find.text(label).last);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      for (final details in errors) {
        debugPrint('OVERFLOW $label WHERE: ${details.context}');
        debugPrint(details.toString());
      }
      FlutterError.onError = oldOnError;
      expect(errors, isEmpty, reason: '$label overflowed at large text');
      FlutterError.onError = errors.add;
      expect(tester.takeException(), isNull);
      expect(find.textContaining(heading), findsWidgets,
          reason: '$label heading missing at large text');
      errors.clear();
    }

    await openAndCheck('Explore', 'Show all');
    await openAndCheck('Archive', 'Every ayat');
    await openAndCheck('About', '17-year journey');
    FlutterError.onError = oldOnError;
  });

  testWidgets('Admin gate holds at the biggest text size', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    final errors = <FlutterErrorDetails>[];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = oldOnError);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: AdminGateScreen(controller: controller, onExitAdmin: () {}),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    FlutterError.onError = oldOnError;
    for (final details in errors) {
      debugPrint(details.toString());
    }
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('admin'), findsWidgets);
  });

  testWidgets('Small 320 phone holds home', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    final errors = <FlutterErrorDetails>[];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = oldOnError);
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    FlutterError.onError = oldOnError;
    for (final details in errors) {
      debugPrint('SMALL HOME OVERFLOW WHERE: ${details.context}');
      debugPrint(details.toString());
    }
    expect(errors, isEmpty, reason: 'Home overflowed on 320 phone');
    expect(find.text('Start reading'), findsOneWidget);
  });


  testWidgets('Urdu hero reads right to left', (tester) async {
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await controller.setLanguage('ur');
    addTearDown(() => AppStrings.setLocale('en'));
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);
    final hero = find.text('ہم یہاں کیوں ہیں؟');
    expect(hero, findsWidgets);
    expect(
      Directionality.of(tester.element(hero.first)),
      TextDirection.rtl,
    );
    expect(find.textContaining('ہر روز ایک آیت'), findsWidgets);
  });

  testWidgets('Hindi hero holds on 320 phone at large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      AppStrings.setLocale('en');
    });
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await controller.setLanguage('hi');
    final errors = <FlutterErrorDetails>[];
    final oldOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    FlutterError.onError = oldOnError;
    expect(errors, isEmpty, reason: 'Hindi hero overflowed on 320 phone');
    expect(find.text('हम यहाँ क्यों हैं?'), findsWidgets);
    expect(find.text('पढ़ना शुरू करें'), findsOneWidget);
  });

  testWidgets('Reading Settings shows language picker', (tester) async {
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);
    await tester.tap(find.byKey(const Key('home-settings-button')));
    await settle(tester);
    // Language is first in the sheet, visible without any scrolling.
    expect(find.text('Language'), findsOneWidget);
    // Native name on every row, with the English gloss in
    // brackets beside it so each row is identifiable.
    for (final native in ['English', 'বাংলা', 'اردو', 'हिन्दी', 'Español']) {
      expect(find.text(native), findsOneWidget, reason: native);
    }
    for (final suffix in ['(Bangla)', '(Urdu)', '(Hindi)', '(Spanish)']) {
      expect(find.text(suffix), findsOneWidget, reason: suffix);
    }
    // Native names must carry every script font as fallback, or
    // हिन्दी renders blank with an Arabic-only fallback list.
    final hindiLabel = tester.widget<Text>(find.text('हिन्दी'));
    expect(hindiLabel.style?.fontFamilyFallback,
        contains('Noto Sans Devanagari'));
    expect(hindiLabel.style?.fontFamilyFallback,
        contains('Hind Siliguri'));
    // Each row sets its own explicit family at size 22.
    expect(hindiLabel.style?.fontFamily, 'Noto Sans Devanagari');
    expect(hindiLabel.style?.fontSize, 22);
    final banglaLabel = tester.widget<Text>(find.text('বাংলা'));
    expect(banglaLabel.style?.fontFamily, 'Noto Sans Bengali');
    expect(banglaLabel.style?.fontSize, 22);
    // Bengali is bundled only at 400 and 700, so the row must ask
    // for the bold cut or it renders thin and washed out on dark.
    expect(banglaLabel.style?.fontWeight, FontWeight.w700);
    final urduLabel = tester.widget<Text>(find.text('اردو'));
    expect(urduLabel.style?.fontFamily, 'Noto Nastaliq Urdu');
    expect(urduLabel.style?.fontSize, 22);
    expect(urduLabel.style?.fontWeight, FontWeight.w700);
    // Urdu row carries its own direction and locale, even in
    // the English interface, or Nastaliq lays out wrong.
    expect(urduLabel.textDirection, TextDirection.rtl);
    expect(urduLabel.locale, const Locale('ur'));
    expect(banglaLabel.textDirection, TextDirection.ltr);
    expect(banglaLabel.locale, const Locale('bn'));
    // Hind Siliguri stays as the Bangla label fallback.
    expect(banglaLabel.style?.fontFamilyFallback,
        contains('Hind Siliguri'));
    // English gloss is left to right, English locale, body face.
    final urduGloss = tester.widget<Text>(find.text('(Urdu)'));
    expect(urduGloss.textDirection, TextDirection.ltr);
    expect(urduGloss.locale, const Locale('en'));
    expect(urduGloss.style?.fontFamily, 'Noto Sans');
    final englishLabel = tester.widget<Text>(find.text('English'));
    expect(englishLabel.style?.fontFamily, 'Noto Sans');
    expect(englishLabel.style?.fontSize, 22);
    final spanishLabel = tester.widget<Text>(find.text('Español'));
    expect(spanishLabel.style?.fontFamily, 'Noto Sans');
    expect(spanishLabel.style?.fontSize, 22);
    // Tall line box plus larger tile padding, or the top of اردو
    // clips against its row border at size 22.
    expect(urduLabel.style?.height, greaterThanOrEqualTo(2.6));
    final urduTile = tester.widget<ListTile>(
      find.byKey(const Key('language-option-ur')),
    );
    expect(urduTile.minTileHeight, greaterThanOrEqualTo(170));
    expect(urduTile.contentPadding!.resolve(TextDirection.ltr).top,
        greaterThanOrEqualTo(32));
    expect(urduTile.contentPadding!.resolve(TextDirection.ltr).bottom,
        greaterThanOrEqualTo(20));
    // Render proof, not just numbers on the widget: the painted
    // Urdu label must sit inside its tile with clear headroom
    // above it, and the tile must actually render tall.
    final urduTileRect =
        tester.getRect(find.byKey(const Key('language-option-ur')));
    final urduLabelRect = tester.getRect(find.text('اردو'));
    expect(urduTileRect.height, greaterThanOrEqualTo(170));
    expect(urduLabelRect.top - urduTileRect.top,
        greaterThanOrEqualTo(40));
    expect(urduTileRect.bottom - urduLabelRect.bottom,
        greaterThanOrEqualTo(32));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('language-option-hi')), findsOneWidget);
    expect(
      find.textContaining('full entry text'),
      findsWidgets,
    );
    // Language rows sit above Dark mode, at the top of the one sheet.
    final languageY = tester.getTopLeft(find.text('Language')).dy;
    final darkY = tester.getTopLeft(find.text('Dark mode')).dy;
    expect(languageY, lessThan(darkY));
    // Plain words for the state, and a sun in the switch while light.
    expect(find.textContaining('Light screen is on'), findsOneWidget);
    expect(find.textContaining('On now'), findsNothing);
    expect(find.textContaining('Off now'), findsNothing);
    final darkSwitch = tester.widget<Switch>(
      find.byKey(const Key('dark-mode-switch')),
    );
    expect(darkSwitch.thumbIcon!.resolve({})!.icon,
        Icons.light_mode_rounded);
    expect(
      darkSwitch.thumbIcon!.resolve({WidgetState.selected})!.icon,
      Icons.dark_mode_rounded,
    );
  });


  testWidgets('English settings labels render in English only, explicit font',
      (tester) async {
    AppStrings.setLocale('en');
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.runAsync(() => controller.setLanguage('en'));
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);
    await tester.tap(find.byKey(const Key('home-settings-button')));
    await settle(tester);
    // Every settings label in the active language, English here.
    // Language names themselves stay native, that is the picker.
    for (final label in [
      'Reading Settings',
      'Language',
      'Dark mode',
      'Text size',
      'Small',
      'Medium',
      'Large',
      'Daily reminder in this app',
      'Help for reading and listening',
      'Less movement on screen',
      'Sign language',
      'Braille export',
      'Audio navigation',
      'Offline reading',
      'Save ayat to read without internet',
      'Open welcome guide',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    // No other language's settings words leak into the sheet.
    for (final foreign in [
      'পড়ার সেটিংস',
      'ভাষা',
      'ডার্ক মোড',
      'پڑھنے کی ترتیبات',
      'زبان',
      'ڈارک موڈ',
      'पढ़ने की सेटिंग्स',
      'भाषा',
      'डार्क मोड',
      'Ajustes de lectura',
      'Idioma',
      'Modo oscuro',
    ]) {
      expect(find.text(foreign), findsNothing, reason: foreign);
    }
    // Labels carry an explicit bundled family, never a system
    // name CanvasKit cannot load. Heading is the display face,
    // the rest the English body face.
    final heading = tester.widget<Text>(find.text('Reading Settings'));
    expect(heading.style?.fontFamily, 'Noto Serif Display');
    for (final label in [
      'Language',
      'Dark mode',
      'Text size',
      'Help for reading and listening',
      'Sign language',
      'Offline reading',
    ]) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.style?.fontFamily, 'Noto Sans', reason: label);
      for (final fallback in text.style?.fontFamilyFallback ?? const []) {
        expect(
          const {
            'Noto Serif Display',
            'Noto Sans',
            'Noto Naskh Arabic',
            'Hind Siliguri',
            'Noto Sans Bengali',
            'Noto Sans Devanagari',
            'Noto Nastaliq Urdu',
          },
          contains(fallback),
          reason: '$label fallback $fallback is not bundled',
        );
      }
    }
    // Render proof in the English interface: every native row
    // paints with its own explicit family at size 22 beside
    // its English gloss, even though the sheet words are English.
    // This is the exact view where script names once went blank.
    for (final (native, family) in [
      ('English', 'Noto Sans'),
      ('বাংলা', 'Noto Sans Bengali'),
      ('اردو', 'Noto Nastaliq Urdu'),
      ('हिन्दी', 'Noto Sans Devanagari'),
      ('Español', 'Noto Sans'),
    ]) {
      final row = find.text(native);
      expect(row, findsOneWidget, reason: native);
      final text = tester.widget<Text>(row);
      expect(text.style?.fontFamily, family, reason: native);
      expect(text.style?.fontSize, 22, reason: native);
      expect(text.data, native, reason: 'native name on $native');
      final rect = tester.getRect(row);
      expect(rect.width, greaterThan(0), reason: native);
      expect(rect.height, greaterThan(30), reason: native);
    }
    for (final suffix in ['(Bangla)', '(Urdu)', '(Hindi)', '(Spanish)']) {
      expect(find.text(suffix), findsOneWidget, reason: suffix);
    }
    // Urdu row keeps its larger Nastaliq padding in English too.
    final urduTile = tester.widget<ListTile>(
      find.byKey(const Key('language-option-ur')),
    );
    expect(urduTile.minTileHeight, greaterThanOrEqualTo(170));
    expect(urduTile.contentPadding!.resolve(TextDirection.ltr).top,
        greaterThanOrEqualTo(32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dark settings sheet keeps Bangla row ivory and bold',
      (tester) async {
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.runAsync(() => controller.setDarkMode(true));
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);
    await tester.tap(find.byKey(const Key('home-settings-button')));
    await settle(tester);
    final banglaLabel = tester.widget<Text>(find.text('বাংলা'));
    expect(banglaLabel.style?.color, AppColors.onPine);
    expect(banglaLabel.style?.fontFamily, 'Noto Sans Bengali');
    expect(banglaLabel.style?.fontSize, 22);
    expect(banglaLabel.style?.fontWeight, FontWeight.w700);
    final urduLabel = tester.widget<Text>(find.text('اردو'));
    expect(urduLabel.style?.color, AppColors.onPine);
    expect(tester.takeException(), isNull);
  });

  test('admin inputs are white and controls match deep green', () {
    final theme = buildAppTheme();
    expect(theme.inputDecorationTheme.fillColor, Colors.white);
    expect(theme.checkboxTheme.shape, isNotNull);
    expect(theme.sliderTheme.thumbShape, isNotNull);
  });

  testWidgets('Admin tabs Back Next preserve the entry being edited', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: AdminEditorScreen(controller: controller, onExitAdmin: () {})),
    ));
    await settle(tester);
    final chip = find.textContaining('51:56');
    expect(chip, findsWidgets);
    await tester.ensureVisible(chip.first);
    await tester.tap(chip.first);
    await settle(tester);
    expect(find.text('Editing ayat 51-56'), findsOneWidget);
    // Next from the first part must not switch to a new empty ayat.
    await tester.tap(find.text('Next part'));
    await settle(tester);
    expect(find.text('Editing ayat 51-56'), findsOneWidget);
    expect(find.text('New ayat, not saved yet'), findsNothing);
    // Jump by tab, then Back, fields still hold 51:56 values.
    await tester.tap(find.text('2 Ayat'));
    await settle(tester);
    expect(find.text('Editing ayat 51-56'), findsOneWidget);
    await tester.tap(find.text('Back'));
    await settle(tester);
    await tester.tap(find.text('Details'));
    await settle(tester);
    expect(find.text('Editing ayat 51-56'), findsOneWidget);
    final fieldTexts = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .map((f) => f.controller?.text ?? '')
        .toList();
    expect(fieldTexts, contains('51'));
    expect(fieldTexts, contains('56'));
    expect(find.byKey(const Key('admin-step-tabs')), findsOneWidget);
  });

  testWidgets('Admin Tools has no blank tail or Step 7 heading', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: AdminEditorScreen(controller: controller, onExitAdmin: () {})),
    ));
    await settle(tester);
    final sections = find.byKey(const Key('admin-form-sections'));
    expect(tester.getSize(sections).height, greaterThan(0));
    // Status sits fully above the bottom save bar at first paint,
    // never clipped by the fold.
    expect(find.byKey(const Key('admin-status-field')), findsOneWidget);
    expect(
        tester.getRect(find.byKey(const Key('admin-status-field'))).bottom,
        lessThanOrEqualTo(
            tester.getRect(find.byKey(const Key('admin-save-bar'))).top));
    await tester.ensureVisible(find.text('Tools'));
    await tester.pump();
    await tester.tap(find.text('Tools'));
    await settle(tester);
    expect(find.text('Step 7: Think About It'), findsNothing);
    expect(tester.getSize(sections).height, 0);
    await tester.ensureVisible(find.text('Details'));
    await tester.pump();
    await tester.tap(find.text('Details'));
    await settle(tester);
    expect(tester.getSize(sections).height, greaterThan(0));
  });
  testWidgets('Admin search and tabs stay sticky at narrow 555 width', (tester) async {
    tester.view.physicalSize = const Size(555, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: AdminEditorScreen(controller: controller, onExitAdmin: () {})),
    ));
    await settle(tester);
    expect(find.byKey(const Key('admin-sticky-search')), findsOneWidget);
    expect(find.byKey(const Key('admin-step-tabs')), findsOneWidget);
    expect(find.text('Find an ayat'), findsNothing);
    expect(find.text('New'), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const Key('admin-sticky-search'))).dy, 0);
    expect(tester.getTopLeft(find.byKey(const Key('admin-step-tabs'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('admin-sticky-search'))).dy));
    expect(tester.getTopLeft(find.byKey(const Key('admin-scroll'))).dy,
        greaterThan(tester.getTopLeft(find.byKey(const Key('admin-step-tabs'))).dy));
    // Sticky stack stays compact so the form keeps the screen.
    final stickyHeight = tester.getSize(find.byKey(const Key('admin-sticky-search'))).height + tester.getSize(find.byKey(const Key('admin-step-tabs'))).height + tester.getSize(find.byKey(const Key('admin-save-bar'))).height;
    expect(stickyHeight, lessThan(230));
    // Compact top padding brings Status toward the fold, and
    // bottom padding lets last fields clear the save bar.
    final adminScroll = tester.widget<SingleChildScrollView>(
        find.byKey(const Key('admin-scroll')));
    expect((adminScroll.padding as EdgeInsets).top, lessThanOrEqualTo(12));
    expect((adminScroll.padding as EdgeInsets).bottom,
        greaterThanOrEqualTo(72));
    expect((adminScroll.padding as EdgeInsets).bottom, lessThanOrEqualTo(96));
    final firstField = tester.widget<TextField>(find.descendant(
        of: find.byType(TextFormField).first,
        matching: find.byType(TextField)));
    expect(firstField.scrollPadding.top, greaterThanOrEqualTo(96));
    expect(firstField.scrollPadding.bottom, greaterThanOrEqualTo(160));
    // Every step tab is fully on screen at 555, none cut at the edge.
    for (final label in ['Details', '1 Question', '5 Compare', '7 Think', 'Tools']) {
      final rect = tester.getRect(find.text(label));
      expect(rect.left, greaterThanOrEqualTo(0), reason: label);
      expect(rect.right, lessThanOrEqualTo(555), reason: label);
    }
    expect(tester.takeException(), isNull);
    // Scroll the form: search and tabs must not move away.
    final before = tester.getTopLeft(find.byKey(const Key('admin-sticky-search')));
    await tester.drag(find.byKey(const Key('admin-scroll')), const Offset(0, -600));
    await settle(tester);
    expect(tester.getTopLeft(find.byKey(const Key('admin-sticky-search'))), before);
    expect(find.byKey(const Key('admin-step-tabs')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dark mode covers the full Explore page, no light cards left',
      (tester) async {
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await controller.setDarkMode(true);
    await tester.pumpWidget(WhyAreWeHereApp(controller: controller));
    await settle(tester);
    await tester.tap(find.text('Explore').first);
    await settle(tester);
    expect(find.textContaining('Duas you can say'), findsWidgets);
    // No card or band on the page may keep a light ivory surface in
    // dark mode. The whole page must go deep green together.
    final lightSurfaces = <Color>{};
    for (final container
        in tester.widgetList<Container>(find.byType(Container))) {
      final decoration = container.decoration;
      if (decoration is BoxDecoration) {
        final color = decoration.color;
        if (color == AppColors.surface || color == AppColors.ivoryWarm) {
          lightSurfaces.add(color!);
        }
      }
    }
    expect(lightSurfaces, isEmpty,
        reason: 'light card surfaces remain in dark mode: $lightSurfaces');
    expect(tester.takeException(), isNull);
  });
  testWidgets('Ayat page marks no nav tab as the open page', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final semantics = tester.ensureSemantics();
    final controller = AppController();
    await tester.runAsync(() => controller.initialize());
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(controller: controller, initialAyatSlug: '51-56'),
      ),
    );
    await settle(tester);
    // The ayat page is not Home, Explore, Archive or About, so no
    // bottom tab may claim to be the open page.
    for (final label in ['Home', 'Explore', 'Archive', 'About']) {
      expect(
        find.bySemanticsLabel(RegExp('^$label · this page is open')),
        findsNothing,
        reason: '$label must not be active on an ayat page',
      );
      expect(find.byKey(Key('bottom-nav-${label.toLowerCase()}')),
          findsOneWidget);
    }
    // On a real tab page that tab, and only that tab, is open.
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          key: const ValueKey('home-shell'),
          controller: controller,
        ),
      ),
    );
    await settle(tester);
    expect(find.bySemanticsLabel(RegExp(r'^Home · this page is open')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Archive · this page is open')), findsNothing);
    semantics.dispose();
  });
}
