import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bayangan lembut kartu: 0 4px 20px -2px rgba(11, 95, 165, 0.06)
const kCardShadow = [
  BoxShadow(
    color: Color(0x0F0B5FA5),
    blurRadius: 20,
    offset: Offset(0, 4),
    spreadRadius: -2,
  ),
];

/// Radius dari design system.
const kRadiusSm = 8.0;
const kRadius = 12.0; // tombol, input, chip
const kRadiusMd = 16.0; // lencana magnitudo
const kRadiusCard = 20.0; // kartu utama

/// Tema Material 3 Siaga (terang dan gelap), nilainya dari siaga_design_system.md
class AppTheme {
  AppTheme._();

  static const _light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0B5FA5),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3E4FF),
    onPrimaryContainer: Color(0xFF001C38),
    secondary: Color(0xFF855300),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFFFDDB8),
    onSecondaryContainer: Color(0xFF2A1700),
    tertiary: Color(0xFF006C44),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFC0FFD7),
    onTertiaryContainer: Color(0xFF002112),
    error: Color(0xFFB12A2E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD7),
    onErrorContainer: Color(0xFF410005),
    surface: Color(0xFFF4F8FC),
    onSurface: Color(0xFF191C20),
    onSurfaceVariant: Color(0xFF414751),
    outline: Color(0xFF656B76),
    outlineVariant: Color(0xFFC1C7D2),
    surfaceDim: Color(0xFFD8DAE0),
    surfaceBright: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFEDF3FA),
    surfaceContainer: Color(0xFFE6EEF7),
    surfaceContainerHigh: Color(0xFFDDE7F2),
    surfaceContainerHighest: Color(0xFFD4DFEC),
  );

  static const _dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA2C9FF),
    onPrimary: Color(0xFF00315B),
    primaryContainer: Color(0xFF0B5FA5),
    onPrimaryContainer: Color(0xFFEAF1FF),
    secondary: Color(0xFFFFB95F),
    onSecondary: Color(0xFF472A00),
    secondaryContainer: Color(0xFF653E00),
    onSecondaryContainer: Color(0xFFFFDDB8),
    tertiary: Color(0xFF71DBA2),
    onTertiary: Color(0xFF003821),
    tertiaryContainer: Color(0xFF005232),
    onTertiaryContainer: Color(0xFFC0FFD7),
    error: Color(0xFFFFB3AE),
    onError: Color(0xFF68000C),
    errorContainer: Color(0xFF8F0D19),
    onErrorContainer: Color(0xFFFFDAD7),
    surface: Color(0xFF111418),
    onSurface: Color(0xFFE1E2E9),
    onSurfaceVariant: Color(0xFFC1C7D2),
    outline: Color(0xFF8B919C),
    outlineVariant: Color(0xFF414751),
    surfaceDim: Color(0xFF111418),
    surfaceBright: Color(0xFF37393E),
    surfaceContainerLowest: Color(0xFF0B0E13),
    surfaceContainerLow: Color(0xFF191C20),
    surfaceContainer: Color(0xFF1D2024),
    surfaceContainerHigh: Color(0xFF272A2F),
    surfaceContainerHighest: Color(0xFF32353A),
  );

  static ThemeData light() => _build(_light);
  static ThemeData dark() => _build(_dark);

  static OutlineInputBorder _border(Color c, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(kRadius),
        borderSide: BorderSide(color: c, width: width),
      );

  static ThemeData _build(ColorScheme s) {
    final base = ThemeData(brightness: s.brightness, useMaterial3: true);
    final text = GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: s.onSurface, displayColor: s.onSurface);
    final buttonText = GoogleFonts.plusJakartaSans(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.1,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kRadius),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: s,
      scaffoldBackgroundColor: s.surface,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: s.surface,
        foregroundColor: s.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: s.primary,
          foregroundColor: s.onPrimary,
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          elevation: 0,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: s.onSurface,
          minimumSize: const Size.fromHeight(52),
          shape: shape,
          side: BorderSide(color: s.outlineVariant),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: s.primary,
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: s.surfaceContainerLowest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _border(s.outlineVariant),
        enabledBorder: _border(s.outlineVariant),
        focusedBorder: _border(s.primary, width: 1.5),
        errorBorder: _border(s.error),
        focusedErrorBorder: _border(s.error, width: 1.5),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: s.surfaceContainerLowest,
        indicatorColor: s.primaryContainer,
        elevation: 3,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: shape,
        side: BorderSide(color: s.outlineVariant),
        backgroundColor: s.surfaceContainerLowest,
        selectedColor: s.primaryContainer,
      ),
    );
  }
}
