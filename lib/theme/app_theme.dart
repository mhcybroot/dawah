import 'package:flutter/material.dart';

/// Calm dawn-and-night-sky design palette and typography system.
abstract final class AppColors {
  // Deep midnight navy
  static const Color navy950 = Color(0xFF08111E);
  static const Color navy900 = Color(0xFF0D1A2D);
  static const Color navy850 = Color(0xFF12233B);
  static const Color navy800 = Color(0xFF192F4D);
  static const Color navy700 = Color(0xFF274368);

  // Soft dawn ivory & paper surfaces
  static const Color paper = Color(0xFFFAF8F3);
  static const Color paperWarm = Color(0xFFF3EFE6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF132033);
  static const Color inkSoft = Color(0xFF3A4A60);
  static const Color inkMuted = Color(0xFF5A6A80);
  static const Color border = Color(0xFFE5DFD2);
  static const Color borderStrong = Color(0xFFD5CCBA);

  // Warm dawn gold accents
  static const Color gold300 = Color(0xFFF2D599);
  static const Color gold400 = Color(0xFFE0B366);
  static const Color gold500 = Color(0xFFC79440);
  static const Color gold600 = Color(0xFF9A6D20);
  static const Color gold700 = Color(0xFF7C5616);
  static const Color goldTint = Color(0x1CC99642);

  // Light ink on navy
  static const Color onNavy = Color(0xFFF3F1EC);
  static const Color onNavySoft = Color(0xFFD5DBE4);
  static const Color onNavyMuted = Color(0xFFA6B4C8);
  static const Color onNavyBorder = Color(0x38F2D599);

  // Honest status tones
  static const Color verifiedBg = Color(0xFFEDF4EF);
  static const Color verifiedInk = Color(0xFF1F5438);
  static const Color pendingBg = Color(0xFFF8F1E4);
  static const Color pendingInk = Color(0xFF7A5212);
  static const Color draftBg = Color(0xFFEDF1F6);
  static const Color draftInk = Color(0xFF274368);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color adaptiveSurface(BuildContext context) =>
      isDark(context) ? const Color(0xFF101E33) : surface;

  static Color adaptiveWarm(BuildContext context) =>
      isDark(context) ? const Color(0xFF14243D) : paperWarm;

  static Color adaptiveHeading(BuildContext context) =>
      isDark(context) ? Colors.white : navy900;

  static Color adaptiveInk(BuildContext context) =>
      isDark(context) ? onNavy : ink;

  static Color adaptiveInkSoft(BuildContext context) =>
      isDark(context) ? onNavySoft : inkSoft;

  static Color adaptiveInkMuted(BuildContext context) =>
      isDark(context) ? onNavyMuted : inkMuted;

  static Color adaptiveBorder(BuildContext context) =>
      isDark(context) ? onNavyBorder : border;

  static Color adaptiveGold(BuildContext context) =>
      isDark(context) ? gold300 : gold600;
}

abstract final class AppTextStyles {
  static const String displayFont = 'Cormorant Garamond';
  static const String bodyFont = 'Inter';
  static const String arabicFont = 'Amiri';

  static TextStyle display(
    double size, {
    Color color = AppColors.navy900,
    FontWeight weight = FontWeight.w500,
    FontStyle style = FontStyle.normal,
    double height = 1.16,
    double letterSpacing = -0.3,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontFamilyFallback: const ['Georgia', 'Times New Roman', 'serif'],
      fontSize: size,
      color: color,
      fontWeight: weight,
      fontStyle: style,
      height: height,
      letterSpacing: letterSpacing,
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
      fontFamily: bodyFont,
      fontFamilyFallback: const ['Roboto', 'Segoe UI', 'sans-serif'],
      fontSize: size,
      color: color,
      fontWeight: weight,
      fontStyle: style,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle arabic(
    double size, {
    Color color = Colors.white,
    FontWeight weight = FontWeight.w400,
    double height = 2.05,
  }) {
    return TextStyle(
      fontFamily: arabicFont,
      fontFamilyFallback: const [
        'Scheherazade New',
        'Noto Naskh Arabic',
        'Traditional Arabic',
        'serif',
      ],
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height,
    );
  }

  static TextStyle eyebrow({Color color = AppColors.gold600}) {
    return body(
      11.5,
      color: color,
      weight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 1.5,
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

ThemeData buildAppTheme() {
  final colorScheme = const ColorScheme.light(
    primary: AppColors.navy900,
    onPrimary: AppColors.onNavy,
    secondary: AppColors.gold500,
    onSecondary: AppColors.navy950,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: Color(0xFF9C2F2F),
    onError: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.paper,
    cardTheme: CardThemeData(elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: AppColors.border))),
    chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
    dividerTheme: const DividerThemeData(space: 32, thickness: 1),
    focusColor: AppColors.gold600.withValues(alpha: 0.22),
    filledButtonTheme: FilledButtonThemeData(
      style: _focusRingStyle(AppColors.gold600),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _focusRingStyle(AppColors.gold600),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _focusRingStyle(AppColors.gold600,
          restingSide: AppColors.borderStrong),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _focusRingStyle(AppColors.gold600),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: _focusRingStyle(AppColors.gold600),
    ),
    fontFamily: AppTextStyles.bodyFont,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy950,
      foregroundColor: AppColors.onNavy,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.navy950,
      indicatorColor: const Color(0x2AE0B366),
      surfaceTintColor: Colors.transparent,
      height: 74,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.body(
          11.5,
          color: selected ? AppColors.gold300 : AppColors.onNavyMuted,
          weight: selected ? FontWeight.w600 : FontWeight.w500,
          height: 1.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.gold300 : AppColors.onNavyMuted,
          size: 23,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.paper,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.gold600, width: 1.8),
      ),
      labelStyle: AppTextStyles.body(14, color: AppColors.inkSoft),
      hintStyle: AppTextStyles.body(14, color: AppColors.inkMuted),
    ),
    dividerColor: AppColors.border,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.navy900,
      contentTextStyle: AppTextStyles.body(14, color: AppColors.onNavy),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

ThemeData buildAppDarkTheme() {
  const darkSurface = Color(0xFF101E33);
  const darkBg = AppColors.navy950;
  const darkColorScheme = ColorScheme.dark(
    primary: AppColors.gold400,
    onPrimary: AppColors.navy950,
    secondary: AppColors.gold300,
    onSecondary: AppColors.navy950,
    surface: darkSurface,
    onSurface: AppColors.onNavy,
    error: Color(0xFFE07A7A),
    onError: AppColors.navy950,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: darkColorScheme,
    scaffoldBackgroundColor: darkBg,
    cardTheme: CardThemeData(elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: AppColors.onNavyBorder))),
    chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
    dividerTheme: const DividerThemeData(space: 32, thickness: 1),
    focusColor: AppColors.gold300.withValues(alpha: 0.26),
    filledButtonTheme: FilledButtonThemeData(
      style: _focusRingStyle(AppColors.gold300),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: _focusRingStyle(AppColors.gold300),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: _focusRingStyle(AppColors.gold300,
          restingSide: AppColors.onNavyBorder),
    ),
    textButtonTheme: TextButtonThemeData(
      style: _focusRingStyle(AppColors.gold300),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: _focusRingStyle(AppColors.gold300),
    ),
    fontFamily: AppTextStyles.bodyFont,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy950,
      foregroundColor: AppColors.onNavy,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.navy950,
      indicatorColor: const Color(0x2AE0B366),
      surfaceTintColor: Colors.transparent,
      height: 74,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.body(
          11.5,
          color: selected ? AppColors.gold300 : AppColors.onNavyMuted,
          weight: selected ? FontWeight.w600 : FontWeight.w500,
          height: 1.2,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.gold300 : AppColors.onNavyMuted,
          size: 23,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.onNavyBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.onNavyBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.gold400, width: 1.8),
      ),
      labelStyle: AppTextStyles.body(14, color: AppColors.onNavySoft),
      hintStyle: AppTextStyles.body(14, color: AppColors.onNavyMuted),
    ),
    dividerColor: AppColors.onNavyBorder,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.navy850,
      contentTextStyle: AppTextStyles.body(14, color: AppColors.onNavy),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
