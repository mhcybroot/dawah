import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'l10n/app_strings.dart';
import 'screens/app_shell.dart';
import 'screens/galaxy_progress_screen.dart';
import 'services/page_meta.dart';
import 'services/url_strategy.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Clean browser paths: /, /explore, /archive, /about, /ayat/51-56.
  configureUrlStrategy();
  final controller = AppController()..initialize();
  runApp(WhyAreWeHereApp(controller: controller));
}

class WhyAreWeHereApp extends StatelessWidget {
  const WhyAreWeHereApp({super.key, required this.controller});

  final AppController controller;

  /// Every page and every ayat is a real named route, so the browser
  /// address bar, the back button and copied links all tell the truth.
  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';
    final uri = Uri.tryParse(name) ?? Uri(path: '/');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    if (segments.isNotEmpty && segments.first == 'journey') {
      return MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/journey'),
        builder: (_) => GalaxyProgressScreen(controller: controller),
      );
    }

    AppTab initialTab = AppTab.home;
    String? initialSlug;
    bool showAdmin = false;
    String canonical = '/';

    if (segments.isEmpty || segments.first == 'home') {
      initialTab = AppTab.home;
      canonical = '/';
    } else if (segments.first == 'explore') {
      initialTab = AppTab.explore;
      canonical = '/explore';
    } else if (segments.first == 'archive') {
      initialTab = AppTab.archive;
      canonical = '/archive';
    } else if (segments.first == 'about') {
      initialTab = AppTab.about;
      canonical = '/about';
    } else if (segments.first == 'admin') {
      showAdmin = true;
      canonical = '/admin';
    } else if (segments.first == 'ayat' && segments.length >= 2) {
      initialSlug = Uri.decodeComponent(segments[1]);
      canonical = '/ayat/$initialSlug';
    }

    return MaterialPageRoute<void>(
      settings: RouteSettings(name: canonical, arguments: settings.arguments),
      builder: (_) => AppShell(
        controller: controller,
        initialTab: initialTab,
        initialAyatSlug: initialSlug,
        initialShowAdmin: showAdmin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return MaterialApp(
          title: '${AppConfig.appTitle}: ${AppConfig.tagline}',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          darkTheme: buildAppDarkTheme(),
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // Change the whole screen at once. A slow theme fade left
          // mixed light and dark cards on screen for a few frames.
          themeAnimationDuration: Duration.zero,
          // No fixed initialRoute, so web deep links like /ayat/51-56,
          // /explore and /archive open where the link points, and every
          // tap inside the app pushes a named route that updates the URL.
          onGenerateRoute: _onGenerateRoute,
          builder: (context, child) {
            updatePageMeta(lang: AppStrings.locale, rtl: AppStrings.isRtl);
            final mq = MediaQuery.of(context);
            // Keep the reader's system large-text setting and apply the
            // in-app choice on top of it. Replacing it would silently
            // ignore a phone set to the biggest reading size.
            final systemScale = mq.textScaler.scale(1);
            return MediaQuery(
              data: mq.copyWith(
                textScaler:
                    TextScaler.linear(systemScale * controller.fontScale),
              ),
              child: Directionality(
                // Urdu reads right to left through the whole reader,
                // including dialogs and the settings sheet.
                textDirection: AppStrings.isRtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      },
    );
  }
}
