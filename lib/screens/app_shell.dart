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
/// calm midnight-navy top bar on wider web screens. Admin UI is strictly web-only.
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
  late AppTab _tab = widget.initialTab;
  String? _activeAyatSlug;
  bool _showAdmin = false;
  bool _onboardingPrompted = false;

  @override
  void initState() {
    super.initState();
    _activeAyatSlug = widget.initialAyatSlug;
    _showAdmin = kIsWeb && widget.initialShowAdmin;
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

  void _goTab(AppTab tab) {
    setState(() {
      _tab = tab;
      _activeAyatSlug = null;
      _showAdmin = false;
    });
  }

  void _openAyat(AyatEntry entry) {
    setState(() {
      _activeAyatSlug = entry.slug;
      _showAdmin = false;
    });
  }

  void _openAdmin() {
    if (!kIsWeb) return;
    setState(() {
      _showAdmin = true;
      _activeAyatSlug = null;
    });
  }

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
        final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
        final compactBar = largeText && !isWide;

        final activeEntry = _activeAyatSlug == null
            ? null
            : widget.controller.findBySlug(_activeAyatSlug!);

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
                onOpenAdminWebOnly: kIsWeb ? _openAdmin : null,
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
                          color: AppColors.onNavy,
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
                  label: 'Home',
                  active:
                      !_showAdmin && activeEntry == null && _tab == AppTab.home,
                  onTap: () => _goTab(AppTab.home),
                ),
                _TopNavButton(
                  label: 'Explore',
                  active: !_showAdmin &&
                      activeEntry == null &&
                      _tab == AppTab.explore,
                  onTap: () => _goTab(AppTab.explore),
                ),
                _TopNavButton(
                  label: 'Archive',
                  active: !_showAdmin &&
                      (activeEntry != null || _tab == AppTab.archive),
                  onTap: () => _goTab(AppTab.archive),
                ),
                _TopNavButton(
                  label: 'About',
                  active:
                      !_showAdmin && activeEntry == null && _tab == AppTab.about,
                  onTap: () => _goTab(AppTab.about),
                ),
                if (kIsWeb) ...[
                  const SizedBox(width: 4),
                  _TopNavButton(
                    label: 'Admin',
                    active: _showAdmin,
                    onTap: _openAdmin,
                    subtle: true,
                  ),
                ],
              ] else if (kIsWeb) ...[
                Tooltip(
                  message: 'Admin',
                  child: TextButton.icon(
                  onPressed: _openAdmin,
                  icon: Icon(
                    Icons.edit_note_rounded,
                    size: 18,
                    color: _showAdmin
                        ? AppColors.gold300
                        : AppColors.onNavyMuted,
                  ),
                  label: compactBar
                      ? const SizedBox.shrink()
                      : Text(
                          'Admin',
                          style: AppTextStyles.body(
                            13,
                            color: _showAdmin
                                ? AppColors.gold300
                                : AppColors.onNavyMuted,
                            weight: FontWeight.w500,
                          ),
                        ),
                  ),
                ),
              ],
              Tooltip(
                message: 'Settings',
                child: TextButton.icon(
                key: const Key('home-settings-button'),
                onPressed: () => _openReaderSettings(context),
                icon: Icon(
                  widget.controller.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.tune_rounded,
                  color: AppColors.onNavySoft,
                  size: 18,
                ),
                label: compactBar
                    ? const SizedBox.shrink()
                    : Text(
                        'Settings',
                        style: AppTextStyles.body(
                          13,
                          color: AppColors.onNavySoft,
                          weight: FontWeight.w500,
                        ),
                      ),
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
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.nights_stay_outlined),
                      selectedIcon: Icon(Icons.nights_stay_rounded),
                      label: 'Home',
                      tooltip: 'Home page',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore_rounded),
                      label: 'Explore',
                      tooltip: 'Find answers to big questions',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.auto_stories_outlined),
                      selectedIcon: Icon(Icons.auto_stories_rounded),
                      label: 'Archive',
                      tooltip: 'See all ayat in one place',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.info_outline_rounded),
                      selectedIcon: Icon(Icons.info_rounded),
                      label: 'About',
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
                    style: AppTextStyles.body(13, color: AppColors.inkMuted),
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
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.t('settings_language_note'),
                    style: AppTextStyles.body(12.5, color: AppColors.inkMuted),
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
                            ? AppColors.gold600
                            : AppColors.inkMuted,
                      ),
                      title: Text(
                        language.code == 'en'
                            ? 'English'
                            : '${language.nativeName} (${language.englishName})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.dark_mode_rounded),
                    title: const Text('Dark mode'),
                    subtitle: const Text('Dark screen, easier at night'),
                    value: c.isDarkMode,
                    onChanged: c.setDarkMode,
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
                          12.5,
                          color: AppColors.inkMuted,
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
                          : 'One gentle reminder each day, inside this app',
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
                    'Choose what helps you. Sign language videos, '
                    'braille files and full audio navigation are '
                    'research pending. Your choices are saved on '
                    'this device and will turn on when ready.',
                    style: AppTextStyles.body(12.5, color: AppColors.inkMuted),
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
                    subtitle: const Text('Videos research pending'),
                    value: c.signLanguage,
                    onChanged: (v) => c.setAccessibility(signLanguage: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.blind_rounded),
                    title: const Text('Braille export'),
                    subtitle: const Text('Braille files research pending'),
                    value: c.brailleExport,
                    onChanged: (v) => c.setAccessibility(brailleExport: v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.headphones_rounded),
                    title: const Text('Audio navigation'),
                    subtitle: const Text('Listen and move by voice, research pending'),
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
                    style: AppTextStyles.body(12.5, color: AppColors.inkMuted),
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
                          style: AppTextStyles.body(12, color: AppColors.inkMuted),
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
    this.subtle = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    final fg = active
        ? AppColors.gold300
        : subtle
            ? AppColors.onNavyMuted
            : AppColors.onNavySoft;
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
              active ? const Color(0x24E0B366) : Colors.transparent,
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
