import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/ayat_entry.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'about_screen.dart';
import 'admin/admin_gate_screen.dart';
import 'archive_screen.dart';
import 'ayat_detail_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';

enum AppTab { home, explore, archive, about }

/// Adaptive shell: mobile-first Bottom NavigationBar on Android/iOS/narrow web,
/// calm deep green top bar on wider web screens. Admin UI is strictly web-only.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.controller,
    this.initialTab = AppTab.home,
    this.initialAyatSlug,
    this.initialShowAdmin = false,
  });

  final AppController controller;
  final AppTab initialTab;
  final String? initialAyatSlug;
  final bool initialShowAdmin;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // This shell is one named route. Moving to another page pushes a new
  // named route, so the browser URL and back button stay truthful.
  late final AppTab _tab = widget.initialTab;
  late final String? _activeAyatSlug = widget.initialAyatSlug;
  late final bool _showAdmin = kIsWeb && widget.initialShowAdmin;
  bool _onboardingPrompted = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_maybeShowOnboarding);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowOnboarding());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_maybeShowOnboarding);
    super.dispose();
  }

  void _maybeShowOnboarding() {
    if (_onboardingPrompted ||
        !mounted ||
        widget.controller.isLoading ||
        widget.controller.hasSeenOnboarding ||
        _showAdmin ||
        _activeAyatSlug != null) {
      return;
    }
    _onboardingPrompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openOnboardingDialog();
    });
  }

  void _openOnboardingDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => OnboardingSheet(
        onComplete: () {
          widget.controller.completeOnboarding();
          Navigator.of(dialogCtx).pop();
        },
        onStartFirstQuestion: () {
          final first = widget.controller.startEntry;
          if (first != null) _openAyat(first);
        },
      ),
    );
  }

  void _navigate(String route) {
    if (ModalRoute.of(context)?.settings.name == route) return;
    Navigator.of(context).pushNamed(route);
  }

  void _goTab(AppTab tab) => _navigate(switch (tab) {
        AppTab.home => '/',
        AppTab.explore => '/explore',
        AppTab.archive => '/archive',
        AppTab.about => '/about',
      });

  void _openAyat(AyatEntry entry) => _navigate('/ayat/${entry.slug}');

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final isWide = width >= 900;
        // At the biggest reading size the top bar keeps the logo and
        // icon buttons only, so no word is cut off. Every button keeps
        // a plain tooltip and screen reader label.
        final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.3;
        // Small phones keep the logo mark only. The full wordmark plus
        // the settings button cannot fit a 320 wide bar without
        // overflowing, and the bottom bar already names every page.
        final compactBar = !isWide && (largeText || width < 420);

        final slug = _activeAyatSlug;
        final activeEntry =
            slug == null ? null : widget.controller.findBySlug(slug);

        Widget body;
        if (_showAdmin && kIsWeb) {
          body = AdminGateScreen(
            controller: widget.controller,
            onExitAdmin: () => _goTab(AppTab.home),
          );
        } else if (activeEntry != null) {
          body = AyatDetailScreen(
            controller: widget.controller,
            entry: activeEntry,
            onSelectAyat: _openAyat,
            onBackToArchive: () => _goTab(AppTab.archive),
          );
        } else {
          body = switch (_tab) {
            AppTab.home => HomeScreen(
                controller: widget.controller,
                onOpenAyat: _openAyat,
                onGoArchive: () => _goTab(AppTab.archive),
                onGoExplore: () => _goTab(AppTab.explore),
              ),
            AppTab.explore => ExploreScreen(
                controller: widget.controller,
                onOpenAyat: _openAyat,
              ),
            AppTab.archive => ArchiveScreen(
                controller: widget.controller,
                onOpenAyat: _openAyat,
              ),
            AppTab.about => AboutScreen(
                onGoArchive: () => _goTab(AppTab.archive),
              ),
          };
        }

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Semantics(
              button: true,
              label: '${AppStrings.t('hero_title')}, ${AppStrings.t('tooltip_home')}',
              child: InkWell(
              onTap: () => _goTab(AppTab.home),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const DawnLogoMark(size: 30),
                    if (!compactBar) ...[
                      const SizedBox(width: 10),
                      Text(
                        AppStrings.t('hero_title'),
                        style: AppTextStyles.display(
                          22,
                          color: AppColors.onPine,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ),
            ),
            actions: [
              if (isWide) ...[
                // An ayat page and the admin page are not one of the
                // four tabs, so no tab is marked as this page there.
                // Marking Archive on every ayat page told readers and
                // screen readers they were in the archive when the
                // ayat may have been opened from Home or Explore.
                for (final tab in AppTab.values)
                  _TopNavButton(
                    label: AppStrings.t('nav_${tab.name}'),
                    active: !_showAdmin &&
                        activeEntry == null &&
                        _tab == tab,
                    onTap: () => _goTab(tab),
                  ),
              ],
              IconButton(
                key: const Key('home-settings-button'),
                tooltip: AppStrings.t('settings'),
                onPressed: () => _openReaderSettings(context),
                icon: Icon(
                  widget.controller.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.tune_rounded,
                  color: AppColors.onPineSoft,
                  size: 20,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(top: false, child: body),
          bottomNavigationBar: isWide
              ? null
              : _BottomNav(
                  activeTab: (_showAdmin || activeEntry != null) ? null : _tab,
                  reduceMotion: widget.controller.reduceMotion,
                  onTap: _goTab,
                ),
        );
      },
    );
  }

  void _openReaderSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        return AnimatedBuilder(
          animation: widget.controller,
          builder: (ctx, _) {
            final c = widget.controller;
            // Every settings label carries the active language's
            // bundled face explicitly. A plain style or the tile
            // theme alone left CanvasKit guessing the family, and
            // script labels could paint blank or in a wrong face
            // while the words themselves were correct.
            final labelStyle = AppTextStyles.body(
              16,
              color: AppColors.adaptiveInk(ctx),
              weight: FontWeight.w600,
              height: 1.45,
            );
            final labelBodyStyle = AppTextStyles.body(
              13.5,
              color: AppColors.adaptiveInkSoft(ctx),
              height: 1.5,
            );
            return FractionallySizedBox(
              heightFactor: 0.92,
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.t('reading_settings'),
                    style: AppTextStyles.display(
                      26,
                      color: Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
AppStrings.t('reading_settings_body'),
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkMuted(ctx)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.language_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.t('settings_language'),
                        // Full script fallback, not Arabic only: an
                        // Arabic-only fallback left Devanagari and
                        // Bengali words blank in this sheet.
                        style: AppTextStyles.body(
                          16,
                          color: Theme.of(ctx).colorScheme.onSurface,
                          weight: FontWeight.w600,
                          height: 1.75,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t('settings_language_note'),
                    style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(ctx), height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  for (final language in AppStrings.supportedLanguages)
                    ListTile(
                      key: Key('language-option-${language.code}'),
                      // Vertical padding gives the tall Nastaliq
                      // ascenders room so اردو never clips at the
                      // top of its row.
                      // Nastaliq ink rises far above the baseline
                      // and the tile clips at its border, so the
                      // Urdu row gets deep top and bottom padding
                      // plus a taller floor. 14 was not enough:
                      // the top of اردو still touched the border.
                      contentPadding: EdgeInsets.fromLTRB(
                        10,
                        language.code == 'ur' ? 36 : 8,
                        10,
                        language.code == 'ur' ? 22 : 8,
                      ),
                      minTileHeight: language.code == 'ur' ? 180 : 84,
                      selected: c.languageCode == language.code,
                      // Selected row must read at a glance on the
                      // dark sheet too, where pine800 on pine900
                      // was nearly invisible.
                      selectedTileColor: AppColors.isDark(ctx)
                          ? AppColors.pine700
                          : AppColors.verifiedBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: c.languageCode == language.code
                              ? AppColors.adaptiveAccent(ctx)
                              : AppColors.adaptiveBorder(ctx),
                          width:
                              c.languageCode == language.code ? 1.6 : 1,
                        ),
                      ),
                      leading: Icon(
                        c.languageCode == language.code
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: c.languageCode == language.code
                            ? AppColors.adaptiveAccent(ctx)
                            : AppColors.adaptiveInkMuted(ctx),
                      ),
                      title: Padding(
                        // Extra headroom above the Nastaliq label,
                        // whose strokes rise well above the line.
                        padding: EdgeInsets.only(
                          top: language.code == 'ur' ? 16 : 0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                // Native name first, English gloss
                                // beside it below, so a reader who
                                // cannot read the script still knows
                                // which row is which language.
                                language.nativeName,
                                semanticsLabel: language.englishName,
                                // Urdu row is explicitly right to
                                // left with the Urdu locale, even
                                // while the interface is English.
                                // Without this the Nastaliq label
                                // was laid out as left to right
                                // text in the wrong locale.
                                textDirection: language.isRightToLeft
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                locale: Locale(language.code),
                                // Explicit family per row, set here
                                // on the row itself: हिन्दी in
                                // Devanagari, বাংলা in Noto Sans
                                // Bengali with Hind Siliguri as
                                // fallback, اردو in Nastaliq,
                                // English and Español in Noto Sans.
                                // Never the active locale face,
                                // never fallback order, or a name
                                // paints blank or thin while the
                                // interface is in English.
                                // Size 22 so each name reads at a
                                // glance. Colour is explicit ivory
                                // on dark, ink on light, so বাংলা
                                // stays clear on the dark sheet.
                                // Script faces bundle only 400 and
                                // 700, so script rows ask for the
                                // bold cut.
                                style: TextStyle(
                                  fontFamily: AppTextStyles.nativeFontFor(
                                      language.code),
                                  fontFamilyFallback: const [
                                    AppTextStyles.arabicFont,
                                    AppTextStyles.urduFont,
                                    AppTextStyles.bengaliFallbackFont,
                                    AppTextStyles.bengaliFont,
                                    AppTextStyles.devanagariFont,
                                    AppTextStyles.bodyFont,
                                  ],
                                  fontSize: 22,
                                  color: AppColors.adaptiveInk(ctx),
                                  fontWeight: const {'bn', 'hi', 'ur'}
                                          .contains(language.code)
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  height:
                                      language.code == 'ur' ? 2.65 : 1.8,
                                  letterSpacing: 0,
                                ),
                                strutStyle: StrutStyle(
                                  fontFamily: AppTextStyles.nativeFontFor(
                                      language.code),
                                  fontSize: 22,
                                  height:
                                      language.code == 'ur' ? 2.65 : 1.8,
                                  forceStrutHeight: true,
                                ),
                              ),
                            ),
                            if (language.nativeName !=
                                language.englishName) ...[
                              const SizedBox(width: 10),
                              // English gloss, always left to right
                              // in the English locale and body
                              // face, whatever the row script is.
                              // The native name already carries
                              // the English name for screen
                              // readers, so the gloss is visual
                              // only and excluded from semantics.
                              ExcludeSemantics(
                                child: Text(
                                  '(${language.englishName})',
                                  textDirection: TextDirection.ltr,
                                  locale: const Locale('en'),
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.bodyFont,
                                    fontFamilyFallback: const [
                                      AppTextStyles.bengaliFallbackFont,
                                      AppTextStyles.bengaliFont,
                                      AppTextStyles.devanagariFont,
                                      AppTextStyles.urduFont,
                                    ],
                                    fontSize: 14.5,
                                    color: AppColors.adaptiveInkSoft(ctx),
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      subtitle: Text(
                        language.isReady
                            ? AppStrings.t('ready')
                            : AppStrings.t('research_pending'),
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.adaptiveInkSoft(ctx),
                          weight: FontWeight.w600,
                          height: 1.45,
                        ),
                      ),
                      onTap: () => c.setLanguage(language.code),
                    ),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: 64,
                    leading: Icon(c.isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded),
                    title: Text(AppStrings.t('dark_mode'), style: labelStyle),
                    subtitle: Text(
                      c.isDarkMode
                          ? AppStrings.t('dark_screen_on')
                          : AppStrings.t('light_screen_on'),
                      style: AppTextStyles.body(
                        13.5,
                        color: AppColors.adaptiveInkSoft(ctx),
                        height: 1.45,
                      ),
                    ),
                    trailing: Switch(
                      key: const Key('dark-mode-switch'),
                      value: c.isDarkMode,
                      onChanged: c.setDarkMode,
                      thumbIcon: WidgetStateProperty.resolveWith(
                        (states) => Icon(
                          states.contains(WidgetState.selected)
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          size: 18,
                          color: states.contains(WidgetState.selected)
                              ? (AppColors.isDark(ctx)
                                  ? AppColors.sage300
                                  : AppColors.pine900)
                              : AppColors.sage700,
                        ),
                      ),
                    ),
                    onTap: () => c.setDarkMode(!c.isDarkMode),
                  ),
                  const Divider(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.t('text_size'),
                        style: labelStyle,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.t('text_size_body'),
                        style: AppTextStyles.body(
                          13.5,
                          color: AppColors.adaptiveInkSoft(ctx),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (value, label) in [
                            (0.95, AppStrings.t('small')),
                            (1.0, AppStrings.t('medium')),
                            (1.15, AppStrings.t('large')),
                          ])
                            ChoiceChip(
                              label: Text(
                                label,
                                style: AppTextStyles.body(
                                  14,
                                  color: (c.fontScale <= 0.97
                                              ? 0.95
                                              : c.fontScale >= 1.1
                                                  ? 1.15
                                                  : 1.0) ==
                                          value
                                      ? AppColors.onPine
                                      : AppColors.adaptiveInk(ctx),
                                  weight: FontWeight.w600,
                                ),
                              ),
                              selected: (c.fontScale <= 0.97
                                      ? 0.95
                                      : c.fontScale >= 1.1
                                          ? 1.15
                                          : 1.0) ==
                                  value,
                              onSelected: (_) => c.setFontScale(value),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppStrings.t('daily_reminder_title'), style: labelStyle),
                    subtitle: Text(
                      c.dailyReminderEnabled
                          ? AppStrings.t('settings_reminder_topic', {'topic': c.dailyReminderTopic == 'Any topic' ? AppStrings.t('any_topic') : AppStrings.topicLabel(c.dailyReminderTopic), 'time': c.dailyReminderTime})
                          : AppStrings.t('settings_reminder_body'),
                    ),
                    value: c.dailyReminderEnabled,
                    onChanged: (v) => c.setDailyReminder(enabled: v),
                  ),
                  if (c.dailyReminderEnabled) ...[
                    DropdownButtonFormField<String>(
                      initialValue: c.dailyReminderTopic,
                      decoration: InputDecoration(labelText: AppStrings.t('settings_choose_topic')),
                      items: {
                        'Any topic',
                        ...c.topics,
                      }
                          .map((t) => DropdownMenuItem(value: t, child: Text(t == 'Any topic' ? AppStrings.t('any_topic') : AppStrings.topicLabel(t))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          c.setDailyReminder(enabled: true, topic: val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
                  const Divider(height: 20),
                  Row(
                    children: [
                      Icon(Icons.accessibility_new_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        AppStrings.t('settings_help_title'),
                        style: labelStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t('settings_help_body'),
                    style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(ctx), height: 1.5),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.motion_photos_off_rounded),
                    title: Text(AppStrings.t('calm_motion'), style: labelStyle),
                    subtitle: Text(AppStrings.t('calm_motion_body'), style: labelBodyStyle),
                    value: c.reduceMotion,
                    onChanged: (v) => c.setAccessibility(reduceMotion: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.sign_language_rounded),
                    title: Text(AppStrings.t('sign_language'), style: labelStyle),
                    subtitle: Text(AppStrings.t('sign_language_body'), style: labelBodyStyle),
                    value: c.signLanguage,
                    onChanged: (v) => c.setAccessibility(signLanguage: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.blind_rounded),
                    title: Text(AppStrings.t('braille'), style: labelStyle),
                    subtitle: Text(AppStrings.t('braille_body'), style: labelBodyStyle),
                    value: c.brailleExport,
                    onChanged: (v) => c.setAccessibility(brailleExport: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.headphones_rounded),
                    title: Text(AppStrings.t('audio_nav'), style: labelStyle),
                    subtitle: Text(AppStrings.t('audio_nav_body'), style: labelBodyStyle),
                    value: c.audioNavigation,
                    onChanged: (v) => c.setAccessibility(audioNavigation: v),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Icon(Icons.download_done_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        AppStrings.t('offline_title'),
                        style: labelStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t('offline_body', {'count': c.offlineCachedCount}),
                    style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(ctx), height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: c.entries.isEmpty
                        ? null
                        : () async {
                            await c.saveAllOffline();
                            if (sheetCtx.mounted) {
                              ScaffoldMessenger.of(sheetCtx).showSnackBar(
                                SnackBar(content: Text(AppStrings.t('offline_saved'))),
                              );
                            }
                          },
                    icon: const Icon(Icons.save_alt_rounded),
                    label: Text(AppStrings.t('offline_save'), style: AppTextStyles.body(15, color: AppColors.onPine, weight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          c.isUsingAppwrite ? (c.isReaderSignedIn ? AppStrings.t('reading_saved_account') : AppStrings.t('reading_saved_optional')) : AppStrings.t('reading_saved_device'),
                          style: AppTextStyles.body(14, color: AppColors.adaptiveInkMuted(ctx)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          _openOnboardingDialog();
                        },
                        child: Text(AppStrings.t('open_welcome'), style: AppTextStyles.body(14, color: AppColors.adaptiveAccent(ctx), weight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TopNavButton extends StatelessWidget {
  const _TopNavButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Active page is a solid ivory sage pill with deep green text.
    // A faint tint looked almost the same as the other pages.
    final fg = active ? AppColors.pine950 : AppColors.onPineSoft;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Semantics(
        button: true,
        selected: active,
        label: active ? AppStrings.t('nav_this_page', {'label': label}) : label,
        child: ExcludeSemantics(
          child: TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: fg,
              backgroundColor:
                  active ? AppColors.sage300 : Colors.transparent,
              shape: const StadiumBorder(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
            child: Text(
              label,
              style: AppTextStyles.body(
                13.5,
                color: fg,
                weight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


/// Bottom bar for narrow screens. Built by hand because the stock
/// NavigationBar always marks one destination selected, and on an
/// ayat page or the admin page none of the four tabs is the open
/// page. Colours match the top bar: deep green ground, sage pill
/// behind the open page, ivory words.
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.activeTab,
    required this.reduceMotion,
    required this.onTap,
  });

  final AppTab? activeTab;
  final bool reduceMotion;
  final ValueChanged<AppTab> onTap;

  static const _icons = <AppTab, (IconData, IconData)>{
    AppTab.home: (Icons.nights_stay_outlined, Icons.nights_stay_rounded),
    AppTab.explore: (Icons.explore_outlined, Icons.explore_rounded),
    AppTab.archive: (Icons.auto_stories_outlined, Icons.auto_stories_rounded),
    AppTab.about: (Icons.info_outline_rounded, Icons.info_rounded),
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.pine950,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              for (final tab in AppTab.values)
                Expanded(child: _item(tab)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(AppTab tab) {
    final active = tab == activeTab;
    final label = AppStrings.t('nav_${tab.name}');
    final (icon, selectedIcon) = _icons[tab]!;
    return Semantics(
      button: true,
      selected: active,
      label: active ? AppStrings.t('nav_this_page', {'label': label}) : label,
      child: ExcludeSemantics(
        child: InkWell(
        key: Key('bottom-nav-${tab.name}'),
        onTap: () => onTap(tab),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 3),
              decoration: BoxDecoration(
                color: active ? AppColors.sage300 : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                active ? selectedIcon : icon,
                size: 23,
                color: active ? AppColors.pine950 : AppColors.onPineMuted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(
                11.5,
                color: active ? AppColors.sage300 : AppColors.onPineMuted,
                weight: active ? FontWeight.w700 : FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
