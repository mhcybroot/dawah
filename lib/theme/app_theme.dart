import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Calm deep green and ivory design palette and typography system.
abstract final class AppColors {
  // Deep green. Ivory text on pine900 is 13.3:1, on pine950 higher.
  static const Color pine950 = Color(0xFF06231A);
  static const Color pine900 = Color(0xFF0B2E23);
  static const Color pine850 = Color(0xFF103A2C);
  static const Color pine800 = Color(0xFF174734);
  static const Color pine700 = Color(0xFF20573F);

  // Ivory surfaces. inkMuted on ivory is about 6.8:1 (WCAG AA).
  static const Color ivory = Color(0xFFF7F3E8);
  static const Color ivoryWarm = Color(0xFFEFE9D8);
  static const Color surface = Color(0xFFFFFFFF); // clean white cards on ivory, never beige slabs
  static const Color ink = Color(0xFF14231C);
  static const Color inkSoft = Color(0xFF263B30);
  static const Color inkMuted = Color(0xFF243B2F);
  static const Color border = Color(0xFF7A8B6F); // 3.3:1 on ivory, clear card edge
  static const Color borderStrong = Color(0xFF6E8563);

  // Sage accents. sage600 on ivory is about 6.2:1 (WCAG AA);
  static const Color sage300 = Color(0xFFCDE3D2);
  static const Color sage400 = Color(0xFFA9CBB4);
  static const Color sage500 = Color(0xFF38664E);
  static const Color sage600 = Color(0xFF2A6347);
  static const Color sage700 = Color(0xFF1E4D36);
  static const Color sageTint = Color(0x1F2A6347);

  // Ivory and pale sage on deep green, all above 7:1 on pine950.
  static const Color onPine = Color(0xFFF7F3E8);
  static const Color onPineSoft = Color(0xFFDCE8D8);
  static const Color onPineMuted = Color(0xFFCBDEC9);
  static const Color onPineBorder = Color(0x66CDE3D2);

  // Honest status tones
  static const Color verifiedBg = Color(0xFFE2EFE1);
  static const Color verifiedInk = Color(0xFF1F5438);
  static const Color pendingBg = Color(0xFFF1E8CF);
  static const Color pendingInk = Color(0xFF63490E);
  static const Color draftBg = Color(0xFFE6EEE4);
  static const Color draftInk = Color(0xFF20573F);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color adaptiveSurface(BuildContext context) =>
      isDark(context) ? const Color(0xFF0E3528) : surface;

  static Color adaptiveWarm(BuildContext context) =>
      isDark(context) ? const Color(0xFF123B2C) : ivoryWarm;

  static Color adaptiveHeading(BuildContext context) =>
      isDark(context) ? onPine : pine900;

  static Color adaptiveInk(BuildContext context) =>
      isDark(context) ? onPine : ink;

  static Color adaptiveInkSoft(BuildContext context) =>
      isDark(context) ? onPineSoft : inkSoft;

  static Color adaptiveInkMuted(BuildContext context) =>
      isDark(context) ? onPineMuted : inkMuted;

  static Color adaptiveBorder(BuildContext context) =>
      isDark(context) ? onPineBorder : border;

  static Color adaptiveAccent(BuildContext context) =>
      isDark(context) ? sage300 : sage600;
}

abstract final class AppTextStyles {
  static const String displayFont = 'Noto Serif Display';
  static const String bodyFont = 'Noto Sans';
  static const String arabicFont = 'Noto Naskh Arabic';
  static const String bengaliFont = 'Hind Siliguri';
  // Per-glyph fallback for Bengali codepoints Hind Siliguri does
  // not carry (U+09F2, U+09FC to U+09FE). Verified against the
  // bundled binaries: Hind cmap 427, Bengali block 92 of 128,
  // Noto Sans Bengali covers the four Hind misses.
  static const String bengaliFallbackFont = 'Noto Sans Bengali';
  static const String devanagariFont = 'Noto Sans Devanagari';
  static const String urduFont = 'Noto Nastaliq Urdu';

  // Script-safe line height. Devanagari matras sit above and below
  // the headline, Bengali has tall conjuncts, and Urdu Nastaliq
  // stacks diagonally, so Latin-tight leading clips all three.
  // Letter spacing is forced to zero for those scripts because it
  // breaks joined and stacked letterforms.
  static double _minDisplayHeight(double height) => switch (AppStrings.locale) {
        'hi' => height < 1.38 ? 1.38 : height,
        'bn' => height < 1.32 ? 1.32 : height,
        'ur' => height < 2.6 ? 2.6 : height,
        _ => height,
      };

  static double _minBodyHeight(double height) => switch (AppStrings.locale) {
        'hi' => height < 1.75 ? 1.75 : height,
        'bn' => height < 1.7 ? 1.7 : height,
        'ur' => height < 2.6 ? 2.6 : height,
        _ => height,
      };

  static double _safeLetterSpacing(double spacing) =>
      const {'bn', 'ur', 'hi'}.contains(AppStrings.locale) ? 0 : spacing;

  /// The current language's own bundled face. Hindi reached only
  /// through fallback rendered as replacement boxes wherever a
  /// plain style or the default text theme carried no fallback,
  /// because CanvasKit has no system fonts to fall back to. The
  /// script face must be first, fallback is only for mixed text.
  /// The active language's bundled face, for ThemeData.fontFamily.
  /// A static Latin family there left plain settings labels in
  /// Noto Sans while the words were Bangla, Urdu or Hindi, and
  /// CanvasKit has no system font to rescue them.
  static String get localeFont => _localeFace;

  static String get _localeFace => switch (AppStrings.locale) {
        'bn' => bengaliFont,
        'hi' => devanagariFont,
        'ur' => urduFont,
        _ => bodyFont,
      };

  static bool get _scriptLocale =>
      const {'bn', 'hi', 'ur'}.contains(AppStrings.locale);

  /// Script faces bundle only 400 and 700. Asking for w500 or
  /// w600 quietly fell back to a thin or missing cut.
  static FontWeight _scriptWeight(FontWeight weight) {
    if (!_scriptLocale) return weight;
    return weight.index >= FontWeight.w600.index
        ? FontWeight.w700
        : FontWeight.w400;
  }

  static const List<String> _scriptFallback = [
    arabicFont,
    'Noto Nastaliq Urdu',
    'Hind Siliguri',
    // After Hind so Bangla keeps its own face, before Devanagari
    // so a glyph Hind lacks lands in a Bengali face, not tofu.
    bengaliFallbackFont,
    'Noto Sans Devanagari',
  ];

  static TextStyle display(
    double size, {
    Color color = AppColors.pine900,
    FontWeight weight = FontWeight.w500,
    FontStyle style = FontStyle.normal,
    double height = 1.16,
    double letterSpacing = -0.3,
  }) {
    return TextStyle(
      fontFamily: _scriptLocale ? _localeFace : displayFont,
      // Bundled families only. CanvasKit has no system fonts,
      // so unbundled system names only sent it hunting for a
      // download while script words painted as tofu.
      fontFamilyFallback: const [..._scriptFallback, bodyFont],
      fontSize: size,
      color: color,
      fontWeight: _scriptWeight(weight),
      fontStyle: style,
      height: _minDisplayHeight(height),
      letterSpacing: _safeLetterSpacing(letterSpacing),
    );
  }

  static TextStyle body(
    double size, {
    Color color = AppColors.ink,
    FontWeight weight = FontWeight.w400,
    FontStyle style = FontStyle.normal,
    double height = 1.65,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: _localeFace,
      fontFamilyFallback: const [..._scriptFallback, displayFont],
      fontSize: size,
      color: color,
      fontWeight: _scriptWeight(weight),
      fontStyle: style,
      height: _minBodyHeight(height),
      letterSpacing: _safeLetterSpacing(letterSpacing),
    );
  }

  /// A language name in its own script, set in that script's own
  /// bundled face first, not reached through fallback. Fallback
  /// alone rendered हिन्दी blank once and left বাংলা and اردو at
  /// the mercy of load order. Nastaliq needs the tallest line.
  ///
  /// The Bengali, Devanagari and Nastaliq faces are bundled only
  /// at 400 and 700, so asking for w600 quietly fell back to the
  /// thin 400 cut. On the dark sheet বাংলা then looked washed
  /// out beside the true semibold English rows. Map any weight
  /// at or above w600 to the bundled 700 bold instead.
  /// The bundled face for one language code, named explicitly so
  /// a settings row can set its own family per row instead of
  /// relying on the active locale face or on fallback order.
  // Bangla label face, compared at size 22 bold: Hind Siliguri
  // paints বাংলা, but Noto Sans Bengali is the explicit label
  // face, with fuller Bengali coverage. Hind Siliguri stays
  // the Bangla body face and the label fallback.
  static String nativeFontFor(String code) => switch (code) {
        'bn' => bengaliFallbackFont,
        'hi' => devanagariFont,
        'ur' => urduFont,
        _ => bodyFont,
      };

  static TextStyle nativeScript(
    String code,
    double size, {
    required Color color,
    FontWeight weight = FontWeight.w600,
  }) {
    final family = nativeFontFor(code);
    final scriptWeight = switch (code) {
      'bn' || 'hi' || 'ur' =>
        weight.index >= FontWeight.w600.index ? FontWeight.w700 : weight,
      _ => weight,
    };
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: const [..._scriptFallback, bodyFont],
      fontSize: size,
      color: color,
      fontWeight: scriptWeight,
      // Nastaliq ascenders stack high above the baseline, so the
      // line box must be taller than the glyphs or the top of
      // اردو clips against the row above it.
      height: code == 'ur' ? 2.65 : 1.8,
      letterSpacing: 0,
    );
  }

  static TextStyle arabic(
    double size, {
    Color color = AppColors.onPine,
    FontWeight weight = FontWeight.w400,
    double height = 2.05,
  }) {
    return TextStyle(
      fontFamily: arabicFont,
      fontFamilyFallback: const [
        // Urdu-only letters in an Arabic-styled line must land in
        // Nastaliq, not a missing-glyph box. Bundled faces only,
        // CanvasKit cannot reach system Arabic fonts.
        urduFont,
        bengaliFont,
        bengaliFallbackFont,
        devanagariFont,
        bodyFont,
      ],
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );
  }

  // Small label above a heading. Plain sentence words at a size a
  // young reader can read, never tiny tracked capitals.
  static TextStyle eyebrow({Color color = AppColors.sage700}) {
    return body(
      13.5,
      color: color,
      weight: FontWeight.w700,
      height: 1.35,
    );
  }
}

/// Keyboard focus must be easy to see on every button, in plain sight,
/// so a reader who cannot use a mouse always knows where they are.
ButtonStyle _focusRingStyle(Color ring, {Color? restingSide}) {
  return ButtonStyle(
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: ring, width: 2.5);
      }
      if (restingSide != null) {
        return BorderSide(color: restingSide, width: 1.2);
      }
      return null;
    }),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return ring.withValues(alpha: 0.16);
      }
      if (states.contains(WidgetState.hovered)) {
        return ring.withValues(alpha: 0.08);
      }
      return null;
    }),
  );
}

/// Every default text style carries the script face and fallback.
/// Without this, any Text with a plain style (settings headings,
/// chip labels) used the default theme font alone and Hindi,
/// Bangla and Urdu painted as replacement boxes on the web.
TextTheme _scriptTextTheme(Color ink) {
  TextStyle s(double size, FontWeight weight, double height) =>
      AppTextStyles.body(size, color: ink, weight: weight, height: height);
  return TextTheme(
    displayLarge: s(57, FontWeight.w400, 1.12),
    displayMedium: s(45, FontWeight.w400, 1.16),
    displaySmall: s(36, FontWeight.w400, 1.22),
    headlineLarge: s(32, FontWeight.w400, 1.25),
    headlineMedium: s(28, FontWeight.w400, 1.29),
    headlineSmall: s(24, FontWeight.w400, 1.33),
    titleLarge: s(22, FontWeight.w500, 1.27),
    titleMedium: s(16, FontWeight.w600, 1.5),
    titleSmall: s(14, FontWeight.w600, 1.43),
    bodyLarge: s(16, FontWeight.w400, 1.5),
    bodyMedium: s(14, FontWeight.w400, 1.43),
    bodySmall: s(12, FontWeight.w400, 1.33),
    labelLarge: s(14, FontWeight.w600, 1.43),
    labelMedium: s(12, FontWeight.w600, 1.33),
    labelSmall: s(11, FontWeight.w600, 1.45),
  );
}

ThemeData buildAppTheme() {
  final colorScheme = const ColorScheme.light(
    primary: AppColors.pine900,
    onPrimary: AppColors.onPine,
    secondary: AppColors.sage600,
    onSecondary: AppColors.pine950,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: Color(0xFF9C2F2F),
    onError: AppColors.onPine,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.ivory,
    cardTheme: CardThemeData(elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.border))),
    dividerTheme: const DividerThemeData(space: 32, thickness: 1),
    focusColor: AppColors.sage600.withValues(alpha: 0.22),
    filledButtonTheme: FilledButtonThemeData(
      style: _focusRingStyle(AppColors.sage600),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _focusRingStyle(AppColors.sage600),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _focusRingStyle(AppColors.sage600,
          restingSide: AppColors.borderStrong),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _focusRingStyle(AppColors.sage600),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: _focusRingStyle(AppColors.sage600),
    ),
    fontFamily: AppTextStyles.localeFont,
    textTheme: _scriptTextTheme(AppColors.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.pine950,
      foregroundColor: AppColors.onPine,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.pine950,
      indicatorColor: AppColors.sage300,
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.body(
          11.5,
          color: selected ? AppColors.sage300 : AppColors.onPineMuted,
          weight: selected ? FontWeight.w700 : FontWeight.w500,
          height: 1.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.pine950 : AppColors.onPineMuted,
          size: 23,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      // Ivory fill on white cards. White on white read as one
      // beige slab with no field edge at a glance.
      fillColor: AppColors.ivory,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.sage600, width: 1.8),
      ),
      labelStyle: AppTextStyles.body(14, color: AppColors.pine900, weight: FontWeight.w600),
      hintStyle: AppTextStyles.body(14, color: AppColors.inkSoft),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.pine900
            : Colors.white,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.onPine),
      side: const BorderSide(color: AppColors.borderStrong, width: 1.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppColors.surface),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.pine900 : AppColors.surface),
        foregroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.onPine : AppColors.ink),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.borderStrong)),
        textStyle: WidgetStatePropertyAll(AppTextStyles.body(13.5, weight: FontWeight.w600, height: 1.2)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.pine900,
      checkmarkColor: AppColors.onPine,
      side: const BorderSide(color: AppColors.sage700, width: 1.4),
      labelStyle: AppTextStyles.body(13.5, color: AppColors.ink, weight: FontWeight.w600, height: 1.2),
      secondaryLabelStyle: AppTextStyles.body(13.5, color: AppColors.onPine, weight: FontWeight.w600, height: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    sliderTheme: const SliderThemeData(activeTrackColor: AppColors.sage600, inactiveTrackColor: AppColors.borderStrong, thumbColor: AppColors.pine900, trackHeight: 10, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 13), overlayShape: RoundSliderOverlayShape(overlayRadius: 20)),
    dividerColor: AppColors.border,
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.sage700,
      textColor: AppColors.ink,
      titleTextStyle: AppTextStyles.body(16, color: AppColors.ink, weight: FontWeight.w600, height: 1.35),
      subtitleTextStyle: AppTextStyles.body(14, color: AppColors.inkSoft, height: 1.45),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.sage600,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.ivory,
      surfaceTintColor: Colors.transparent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.onPine
            : AppColors.surface,
      ),
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => Icon(
          states.contains(WidgetState.selected)
              ? Icons.check_rounded
              : Icons.close_rounded,
          size: 18,
          color: states.contains(WidgetState.selected)
              ? AppColors.pine900
              : AppColors.sage700,
        ),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.pine800
            : AppColors.sage300,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.pine950
            : AppColors.sage700,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1.6),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.pine900,
      contentTextStyle: AppTextStyles.body(14, color: AppColors.onPine),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

ThemeData buildAppDarkTheme() {
  const darkSurface = Color(0xFF0E3528);
  const darkBg = AppColors.pine950;
  const darkColorScheme = ColorScheme.dark(
    primary: AppColors.sage400,
    onPrimary: AppColors.pine950,
    secondary: AppColors.sage300,
    onSecondary: AppColors.pine950,
    surface: darkSurface,
    onSurface: AppColors.onPine,
    error: Color(0xFFE07A7A),
    onError: AppColors.pine950,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: darkColorScheme,
    scaffoldBackgroundColor: darkBg,
    cardTheme: CardThemeData(elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.onPineBorder))),
    dividerTheme: const DividerThemeData(space: 32, thickness: 1),
    focusColor: AppColors.sage300.withValues(alpha: 0.26),
    filledButtonTheme: FilledButtonThemeData(
      style: _focusRingStyle(AppColors.sage300),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _focusRingStyle(AppColors.sage300),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _focusRingStyle(AppColors.sage300,
          restingSide: AppColors.onPineBorder),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _focusRingStyle(AppColors.sage300),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: _focusRingStyle(AppColors.sage300),
    ),
    fontFamily: AppTextStyles.localeFont,
    textTheme: _scriptTextTheme(AppColors.onPine),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.pine950,
      foregroundColor: AppColors.onPine,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.pine950,
      indicatorColor: AppColors.sage300,
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.body(
          11.5,
          color: selected ? AppColors.sage300 : AppColors.onPineMuted,
          weight: selected ? FontWeight.w700 : FontWeight.w500,
          height: 1.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.pine950 : AppColors.onPineMuted,
          size: 23,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.onPineBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.onPineBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.sage400, width: 1.8),
      ),
      labelStyle: AppTextStyles.body(14, color: AppColors.onPineSoft),
      hintStyle: AppTextStyles.body(14, color: AppColors.onPineMuted),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.sage300 : darkSurface),
      checkColor: const WidgetStatePropertyAll(AppColors.pine950),
      side: const BorderSide(color: AppColors.sage400, width: 1.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(menuStyle: MenuStyle(backgroundColor: WidgetStatePropertyAll(darkSurface), surfaceTintColor: WidgetStatePropertyAll(Colors.transparent))),
    sliderTheme: const SliderThemeData(activeTrackColor: AppColors.sage300, inactiveTrackColor: AppColors.sage500, thumbColor: AppColors.onPine, trackHeight: 10, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 13), overlayShape: RoundSliderOverlayShape(overlayRadius: 20)),
    segmentedButtonTheme: SegmentedButtonThemeData(style: ButtonStyle(backgroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.sage300 : darkSurface), foregroundColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? AppColors.pine950 : AppColors.onPineSoft), side: const WidgetStatePropertyAll(BorderSide(color: AppColors.onPineBorder)))),
    dividerColor: AppColors.onPineBorder,
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.sage300,
      textColor: AppColors.onPine,
      titleTextStyle: AppTextStyles.body(16, color: AppColors.onPine, weight: FontWeight.w600, height: 1.35),
      subtitleTextStyle: AppTextStyles.body(14, color: AppColors.onPineSoft, height: 1.45),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.pine900,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.sage300,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.pine900,
      surfaceTintColor: Colors.transparent,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.pine950
            : AppColors.onPine,
      ),
      thumbIcon: WidgetStateProperty.resolveWith(
        (states) => Icon(
          states.contains(WidgetState.selected)
              ? Icons.check_rounded
              : Icons.close_rounded,
          size: 18,
          color: states.contains(WidgetState.selected)
              ? AppColors.sage300
              : AppColors.pine900,
        ),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.sage300
            : AppColors.pine700,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.onPine
            : AppColors.sage400,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(1.6),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.pine800,
      selectedColor: AppColors.sage300,
      checkmarkColor: AppColors.pine950,
      side: const BorderSide(color: AppColors.sage400, width: 1.4),
      labelStyle: AppTextStyles.body(13.5, color: AppColors.onPine, weight: FontWeight.w600, height: 1.2),
      secondaryLabelStyle: AppTextStyles.body(13.5, color: AppColors.pine950, weight: FontWeight.w600, height: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.pine850,
      contentTextStyle: AppTextStyles.body(14, color: AppColors.onPine),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
