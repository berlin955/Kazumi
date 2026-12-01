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
  final accent = const Color(0xFFE86A33);
  final accentSoft = const Color(0xFFF0A36B);
  final background = isDark ? const Color(0xFF08090C) : const Color(0xFFF4F1EC);
  final surface = isDark ? const Color(0xFF101114) : const Color(0xFFFFFCF8);
  final surfaceHigh =
      isDark ? const Color(0xFF17181C) : const Color(0xFFFFEEE2);
  final outline = isDark ? const Color(0xFF292B31) : const Color(0xFFE4D8CC);
  final onSurface = isDark ? const Color(0xFFF2F0EC) : const Color(0xFF211914);
  final onSurfaceVariant =
      isDark ? const Color(0xFF9BA0AA) : const Color(0xFF71665C);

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
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: outline.withValues(alpha: 0.48)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.transparent,
      selectedColor: accent.withValues(alpha: isDark ? 0.18 : 0.14),
      disabledColor: surface,
      secondarySelectedColor: accentSoft,
      labelStyle: TextStyle(color: onSurfaceVariant, fontWeight: FontWeight.w700),
      secondaryLabelStyle: TextStyle(color: accent, fontWeight: FontWeight.w800),
      side: BorderSide(color: outline.withValues(alpha: 0.68)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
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
      selectedIconTheme: IconThemeData(color: accent),
      unselectedIconTheme: IconThemeData(color: onSurfaceVariant),
      selectedLabelTextStyle:
          TextStyle(color: accent, fontWeight: FontWeight.w800),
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
    tabBarTheme: base.tabBarTheme.copyWith(
      labelColor: accent,
      unselectedLabelColor: onSurfaceVariant,
      indicatorColor: accent,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(fontWeight: FontWeight.w900),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
    ),
    searchBarTheme: base.searchBarTheme.copyWith(
      backgroundColor: WidgetStatePropertyAll(surface),
      hintStyle: WidgetStatePropertyAll(
        TextStyle(color: onSurfaceVariant, fontWeight: FontWeight.w600),
      ),
      textStyle: WidgetStatePropertyAll(
        TextStyle(color: onSurface, fontWeight: FontWeight.w700),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: outline.withValues(alpha: 0.75)),
        ),
      ),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: surface,
      modalBackgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    listTileTheme: base.listTileTheme.copyWith(
      textColor: onSurface,
      iconColor: onSurfaceVariant,
      selectedColor: accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
