import 'package:flutter/material.dart';

ThemeData oledDarkTheme(ThemeData defaultDarkTheme) {
  return defaultDarkTheme.copyWith(
    scaffoldBackgroundColor: Colors.black,
    colorScheme: defaultDarkTheme.colorScheme.copyWith(
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      surface: Colors.black,
      onSurface: Colors.white,
    ),
  );
}

/// High-contrast Rex/iPhone-Duo style shell: warm orange accent, deep surfaces,
/// pill controls and soft separated cards. Applied after the normal Material
/// theme so user font / brightness settings still work.
ThemeData rexTheme(ThemeData base, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final accent = const Color(0xFFFF7A1A);
  final accentSoft = const Color(0xFFFFB25A);
  final background = isDark ? const Color(0xFF0B0C10) : const Color(0xFFF6F1EA);
  final surface = isDark ? const Color(0xFF14161D) : const Color(0xFFFFFBF6);
  final surfaceHigh =
      isDark ? const Color(0xFF1D2029) : const Color(0xFFFFEFE0);
  final outline = isDark ? const Color(0xFF2C303B) : const Color(0xFFE7D8C8);
  final onSurface = isDark ? const Color(0xFFF4F1EA) : const Color(0xFF241A12);
  final onSurfaceVariant =
      isDark ? const Color(0xFFA7ACB8) : const Color(0xFF746657);

  final scheme = base.colorScheme.copyWith(
    brightness: brightness,
    primary: accent,
    onPrimary: Colors.black,
    primaryContainer: isDark ? const Color(0xFF3A220F) : const Color(0xFFFFDDBF),
    onPrimaryContainer: isDark ? const Color(0xFFFFDDBF) : const Color(0xFF3A220F),
    secondary: accentSoft,
    onSecondary: Colors.black,
    surface: surface,
    onSurface: onSurface,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    surfaceContainerHighest: surfaceHigh,
  );

  return base.copyWith(
    scaffoldBackgroundColor: background,
    colorScheme: scheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: background,
      foregroundColor: onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: base.cardTheme.copyWith(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: outline.withValues(alpha: 0.72)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: surface,
      selectedColor: accent,
      disabledColor: surface,
      secondarySelectedColor: accentSoft,
      labelStyle: TextStyle(color: onSurfaceVariant, fontWeight: FontWeight.w700),
      secondaryLabelStyle:
          const TextStyle(color: Colors.black, fontWeight: FontWeight.w800),
      side: BorderSide(color: outline.withValues(alpha: 0.85)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    ),
    navigationBarTheme: base.navigationBarTheme.copyWith(
      backgroundColor: surface,
      indicatorColor: accent.withValues(alpha: isDark ? 0.28 : 0.18),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          color: states.contains(WidgetState.selected) ? accent : onSurfaceVariant,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? accent : onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: base.navigationRailTheme.copyWith(
      backgroundColor: surface,
      indicatorColor: accent.withValues(alpha: isDark ? 0.30 : 0.20),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      selectedIconTheme: const IconThemeData(color: Color(0xFFFF7A1A)),
      unselectedIconTheme: IconThemeData(color: onSurfaceVariant),
      selectedLabelTextStyle:
          const TextStyle(color: Color(0xFFFF7A1A), fontWeight: FontWeight.w800),
      unselectedLabelTextStyle:
          TextStyle(color: onSurfaceVariant, fontWeight: FontWeight.w700),
    ),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
      backgroundColor: accent,
      foregroundColor: Colors.black,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    progressIndicatorTheme: base.progressIndicatorTheme.copyWith(
      color: accent,
      linearTrackColor: surfaceHigh,
      circularTrackColor: surfaceHigh,
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: accent,
      thumbColor: accent,
      inactiveTrackColor: surfaceHigh,
      overlayColor: accent.withValues(alpha: 0.16),
    ),
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        color: onSurface,
        letterSpacing: -0.8,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        color: onSurface,
        fontWeight: FontWeight.w800,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(color: onSurfaceVariant),
    ),
  );
}
