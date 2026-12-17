import 'package:flutter/material.dart';

/// Swiss (International Typographic) style: black on white, one red accent,
/// square corners, no shadows, bold tight sans-serif, hairline rules.
const ink = Color(0xFF111111);
const paper = Colors.white;
const swissRed = Color(0xFFE30613);
const rule = Color(0xFFDDDDDD);

const _sharp = RoundedRectangleBorder();
const _pad = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
const _buttonText = TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2);

final swissTheme = _build();

ThemeData _build() {
  const scheme = ColorScheme.light(
    primary: ink,
    onPrimary: paper,
    secondary: swissRed,
    onSecondary: paper,
    error: swissRed,
    surface: paper,
    onSurface: ink,
    surfaceTint: Colors.transparent,
    outline: ink,
    outlineVariant: rule,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    // Helvetica where the OS ships it (iOS/macOS); Android and web fall back to their system sans.
    fontFamily: 'Helvetica Neue',
  );
  final t = base.textTheme;
  final text = t.copyWith(
    displaySmall: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1.5, height: 1),
    headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -1),
    headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
    titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
    titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.2),
    labelSmall: t.labelSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2),
  ).apply(bodyColor: ink, displayColor: ink);

  return base.copyWith(
    textTheme: text,
    splashFactory: NoSplash.splashFactory,
    dividerTheme: const DividerThemeData(color: rule, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
      shape: const Border(bottom: BorderSide(color: ink, width: 2)),
    ),
    // Cards become grid rows: a heavy rule on top, no box, no shadow.
    cardTheme: const CardThemeData(
      color: paper,
      elevation: 0,
      shape: Border(top: BorderSide(color: ink, width: 2)),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: ink,
      titleTextStyle: text.titleMedium,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: const Color(0xFF555555)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: ink,
        foregroundColor: paper,
        shape: _sharp,
        padding: _pad,
        textStyle: _buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: const BorderSide(color: ink, width: 2),
        shape: _sharp,
        padding: _pad,
        textStyle: _buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: ink, shape: _sharp, textStyle: _buttonText),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: swissRed,
      foregroundColor: paper,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: _sharp,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      border: UnderlineInputBorder(borderSide: BorderSide(color: ink)),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: ink)),
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: swissRed, width: 2)),
      floatingLabelStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
    ),
    chipTheme: const ChipThemeData(
      shape: _sharp,
      side: BorderSide(color: ink),
      backgroundColor: paper,
      selectedColor: ink,
      secondarySelectedColor: ink,
      checkmarkColor: paper,
      showCheckmark: false,
      labelStyle: TextStyle(fontWeight: FontWeight.w700),
      secondaryLabelStyle: TextStyle(color: paper, fontWeight: FontWeight.w700),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(paper),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? swissRed : const Color(0xFFBBBBBB)),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: paper,
      elevation: 0,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? swissRed : ink),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: s.contains(WidgetState.selected) ? swissRed : ink,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: paper),
      shape: _sharp,
      behavior: SnackBarBehavior.fixed,
    ),
    bannerTheme: MaterialBannerThemeData(
      backgroundColor: swissRed,
      contentTextStyle: text.bodyMedium?.copyWith(color: paper, fontWeight: FontWeight.w700),
    ),
    dialogTheme: const DialogThemeData(backgroundColor: paper, shape: _sharp, elevation: 0),
    timePickerTheme: const TimePickerThemeData(backgroundColor: paper, shape: _sharp),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: swissRed),
  );
}
