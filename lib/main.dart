import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'screens/app_shell.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController()..initialize();
  runApp(WhyAreWeHereApp(controller: controller));
}

class WhyAreWeHereApp extends StatelessWidget {
  const WhyAreWeHereApp({super.key, required this.controller});

  final AppController controller;

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';
    final uri = Uri.tryParse(name) ?? Uri(path: '/');
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    AppTab initialTab = AppTab.home;
    String? initialSlug;
    bool showAdmin = false;

    if (segments.isEmpty || segments.first == 'home') {
      initialTab = AppTab.home;
    } else if (segments.first == 'explore') {
      initialTab = AppTab.explore;
    } else if (segments.first == 'archive') {
      initialTab = AppTab.archive;
    } else if (segments.first == 'about') {
      initialTab = AppTab.about;
    } else if (segments.first == 'admin') {
      showAdmin = true;
    } else if (segments.first == 'ayat' && segments.length >= 2) {
      initialSlug = Uri.decodeComponent(segments[1]);
    }

    return MaterialPageRoute<void>(
      settings: settings,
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
          title: '${AppConfig.appTitle} — ${AppConfig.tagline}',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          darkTheme: buildAppDarkTheme(),
          themeMode: controller.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          // No fixed initialRoute, so web deep links like /ayat/51-56,
          // /explore and /archive open where the link points.
          onGenerateRoute: _onGenerateRoute,
          builder: (context, child) {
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
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
