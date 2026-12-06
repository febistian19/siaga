import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Ikon dipilih dari teks deskripsi BMKG (bahasa Indonesia), karena kode
/// cuaca bisa berbeda antar versi data. Glyph sama dengan desain Stitch
/// (Material Symbols): partly_cloudy_day, wb_sunny, rainy, cloud.
IconData weatherIcon(String desc, {bool night = false}) {
  final d = desc.toLowerCase();
  if (d.contains('petir') || d.contains('badai')) return Symbols.thunderstorm;
  if (d.contains('hujan')) return Symbols.rainy;
  if (d.contains('kabur') || d.contains('kabut') || d.contains('asap')) {
    return Symbols.foggy;
  }
  if (d.contains('berawan tebal')) return Symbols.cloud;
  if (d.contains('cerah berawan')) {
    return night ? Symbols.partly_cloudy_night : Symbols.partly_cloudy_day;
  }
  if (d.contains('berawan')) return Symbols.cloud;
  if (d.contains('cerah')) return night ? Symbols.bedtime : Symbols.wb_sunny;
  return Symbols.partly_cloudy_day;
}

/// Matahari (siang) = amber sesuai desain; kondisi lain memakai warna [other].
Color weatherIconColor(String desc,
    {required bool night, required Color other}) {
  final d = desc.toLowerCase();
  final sunny = d.contains('cerah') && !d.contains('hujan');
  return (sunny && !night) ? const Color(0xFFF59E0B) : other;
}
