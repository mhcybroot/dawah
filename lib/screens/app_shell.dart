import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/app_config.dart';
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
              label: 'Why Are We Here, go to home page',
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
                        AppConfig.appTitle,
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
                _TopNavButton(
                  label: AppStrings.t('nav_home'),
                  active:
                      !_showAdmin && activeEntry == null && _tab == AppTab.home,
                  onTap: () => _goTab(AppTab.home),
                ),
                _TopNavButton(
                  label: AppStrings.t('nav_explore'),
                  active: !_showAdmin &&
                      activeEntry == null &&
                      _tab == AppTab.explore,
                  onTap: () => _goTab(AppTab.explore),
                ),
                _TopNavButton(
                  label: AppStrings.t('nav_archive'),
                  active: !_showAdmin &&
                      (activeEntry != null || _tab == AppTab.archive),
                  onTap: () => _goTab(AppTab.archive),
                ),
                _TopNavButton(
                  label: AppStrings.t('nav_about'),
                  active:
                      !_showAdmin && activeEntry == null && _tab == AppTab.about,
                  onTap: () => _goTab(AppTab.about),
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
              : NavigationBar(
                  selectedIndex: _tab.index,
                  onDestinationSelected: (index) =>
                      _goTab(AppTab.values[index]),
                  destinations: [
                    NavigationDestination(
                      icon: Icon(Icons.nights_stay_outlined),
                      selectedIcon: Icon(Icons.nights_stay_rounded),
                      label: AppStrings.t('nav_home'),
                      tooltip: 'Home page',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: AppStrings.t('nav_explore'),
                      tooltip: 'Find answers to big questions',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories_rounded),
                      label: AppStrings.t('nav_archive'),
                      tooltip: 'See all ayat in one place',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.info_outline_rounded),
                      selectedIcon: Icon(Icons.info_rounded),
                      label: AppStrings.t('nav_about'),
                      tooltip: 'About this page and our promise',
                    ),
                  ],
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
                    'Reading Settings',
                    style: AppTextStyles.display(
                      26,
                      color: Theme.of(ctx).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Make reading easy for your eyes. '
                    'Changes save on this device.',
                    style: AppTextStyles.body(14, color: AppColors.adaptiveInkMuted(ctx)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.language_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        AppStrings.t('settings_language'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamilyFallback: [AppTextStyles.arabicFont],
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
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: 52,
                      leading: Icon(
                        c.languageCode == language.code
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: c.languageCode == language.code
                            ? AppColors.adaptiveAccent(ctx)
                            : AppColors.adaptiveInkMuted(ctx),
                      ),
                      title: Text(
                        language.code == 'en'
                            ? 'English'
                            : '${language.nativeName} (${language.englishName})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamilyFallback: [AppTextStyles.arabicFont],
                        ),
                      ),
                      subtitle: Text(
                        language.isReady
                            ? 'Ready'
                            : 'Translation research pending, English for now',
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
                    title: Text(AppStrings.t('dark_mode')),
                    subtitle: Text(
                      c.isDarkMode
                          ? 'Dark screen is on, easier at night'
                          : 'Light screen is on, use the switch for dark',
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
                      const Text(
                        'Text size',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose small, medium or large letters.',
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
                          for (final (value, label) in const [
                            (0.95, 'Small'),
                            (1.0, 'Medium'),
                            (1.15, 'Large'),
                          ])
                            ChoiceChip(
                              label: Text(label),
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
                    title: const Text('Daily reminder in this app'),
                    subtitle: Text(
                      c.dailyReminderEnabled
                          ? 'Topic: ${c.dailyReminderTopic} (${c.dailyReminderTime})'
                          : 'One reminder each day, inside this app',
                    ),
                    value: c.dailyReminderEnabled,
                    onChanged: (v) => c.setDailyReminder(enabled: v),
                  ),
                  if (c.dailyReminderEnabled) ...[
                    DropdownButtonFormField<String>(
                      initialValue: c.dailyReminderTopic,
                      decoration: const InputDecoration(
                        labelText: 'Choose a topic for the reminder',
                      ),
                      items: {
                        'Any topic',
                        ...c.topics,
                      }
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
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
                  const Row(
                    children: [
                      Icon(Icons.accessibility_new_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Help for reading and listening',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose what helps you. Big text, dark mode, '
                    'audio recitation and screen reader labels work '
                    'now. Sign language videos and braille files are '
                    'not ready yet, your choice is saved on this '
                    'device and will turn on when they are.',
                    style: AppTextStyles.body(14.5, color: AppColors.adaptiveInkSoft(ctx), height: 1.5),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.motion_photos_off_rounded),
                    title: const Text('Less movement on screen'),
                    subtitle: const Text('Calm screen, less moving pictures'),
                    value: c.reduceMotion,
                    onChanged: (v) => c.setAccessibility(reduceMotion: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.sign_language_rounded),
                    title: const Text('Sign language'),
                    subtitle: const Text('Not ready yet, choice saved for when videos come'),
                    value: c.signLanguage,
                    onChanged: (v) => c.setAccessibility(signLanguage: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.blind_rounded),
                    title: const Text('Braille export'),
                    subtitle: const Text('Not ready yet, choice saved for when files come'),
                    value: c.brailleExport,
                    onChanged: (v) => c.setAccessibility(brailleExport: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.headphones_rounded),
                    title: const Text('Audio navigation'),
                    subtitle: const Text('Audio recitation works now on every ayat page'),
                    value: c.audioNavigation,
                    onChanged: (v) => c.setAccessibility(audioNavigation: v),
                  ),
                  const Divider(height: 20),
                  const Row(
                    children: [
                      Icon(Icons.download_done_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Offline reading',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${c.offlineCachedCount} ayat saved on this device. '
                    'Saved ayat open without internet. '
                    'On the web, use your browser menu, Add to Home screen, '
                    'to install this app.',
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
                                const SnackBar(
                                  content: Text(
                                    'Saved. You can read offline now.',
                                  ),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.save_alt_rounded),
                    label: const Text('Save ayat to read without internet'),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Your reading is saved: ${c.isUsingAppwrite ? (c.isReaderSignedIn ? 'online account' : 'this device, account is optional') : 'this device'}',
                          style: AppTextStyles.body(14, color: AppColors.adaptiveInkMuted(ctx)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          _openOnboardingDialog();
                        },
                        child: const Text('Open welcome guide'),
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
    final fg = active ? AppColors.sage300 : AppColors.onPineSoft;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Semantics(
        button: true,
        selected: active,
        label: active ? '$label, this page is open' : label,
        child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: fg,
          backgroundColor:
              active ? const Color(0x24A9CBB4) : Colors.transparent,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
        child: Text(
          label,
          style: AppTextStyles.body(
            13.5,
            color: fg,
            weight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        ),
      ),
    );
  }
}
