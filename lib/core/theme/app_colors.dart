import 'package:flutter/material.dart';

/// Warna brand dan warna semantik magnitudo (dari siaga_design_system.md).
class AppColors {
  AppColors._();

  static const oceanBlue = Color(0xFF0B5FA5);
  static const oceanBlueLight = Color(0xFF0E70C2); // ujung gradien kartu cuaca
  static const oceanBlueDeep = Color(0xFF063B6B); // dasar gradien splash
  static const warmAmber = Color(0xFFF59E0B);
}

enum MagnitudeLevel { ringan, sedang, kuat }

/// Warna lencana magnitudo. Warna tidak berdiri sendiri: selalu dipasangkan
/// dengan angka magnitudo dan label teks (aksesibilitas).
class MagnitudeStyle {
  const MagnitudeStyle({
    required this.level,
    required this.background,
    required this.foreground,
    required this.container,
    required this.onContainer,
  });

  final MagnitudeLevel level;
  final Color background;
  final Color foreground;
  final Color container;
  final Color onContainer;

  String get label => switch (level) {
        MagnitudeLevel.ringan => 'Ringan',
        MagnitudeLevel.sedang => 'Sedang',
        MagnitudeLevel.kuat => 'Kuat',
      };
}

/// Di bawah M4.0 = hijau, M4.0-5.9 = amber, M6.0 ke atas = merah.
MagnitudeStyle magnitudeStyle(double magnitude, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  if (magnitude < 4.0) {
    return MagnitudeStyle(
      level: MagnitudeLevel.ringan,
      background: dark ? const Color(0xFF71DBA2) : const Color(0xFF006C44),
      foreground: dark ? const Color(0xFF003821) : Colors.white,
      container: dark ? const Color(0xFF005232) : const Color(0xFFC0FFD7),
      onContainer: dark ? const Color(0xFFC0FFD7) : const Color(0xFF002112),
    );
  }
  if (magnitude < 6.0) {
    return MagnitudeStyle(
      level: MagnitudeLevel.sedang,
      background: dark ? const Color(0xFFFFB95F) : const Color(0xFF855300),
      foreground: dark ? const Color(0xFF472A00) : Colors.white,
      container: dark ? const Color(0xFF653E00) : const Color(0xFFFFDDB8),
      onContainer: dark ? const Color(0xFFFFDDB8) : const Color(0xFF2A1700),
    );
  }
  return MagnitudeStyle(
    level: MagnitudeLevel.kuat,
    background: dark ? const Color(0xFFFFB3AE) : const Color(0xFFB12A2E),
    foreground: dark ? const Color(0xFF68000C) : Colors.white,
    container: dark ? const Color(0xFF8F0D19) : const Color(0xFFFFDAD7),
    onContainer: dark ? const Color(0xFFFFDAD7) : const Color(0xFF410005),
  );
}
