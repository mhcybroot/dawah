import 'package:flutter_web_plugins/url_strategy.dart';

/// Real paths in the browser address bar, no # fragment, so every page
/// and every ayat has a clean link that can be copied and shared.
void configureUrlStrategy() => usePathUrlStrategy();
