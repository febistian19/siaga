import 'package:flutter/material.dart';

/// Ikon dipilih dari teks deskripsi BMKG (bahasa Indonesia), karena kode
/// cuaca bisa berbeda antar versi data. Ikon SVG bawaan BMKG tidak dipakai.
IconData weatherIcon(String desc, {bool night = false}) {
  final d = desc.toLowerCase();
  if (d.contains('petir') || d.contains('badai')) return Icons.thunderstorm;
  if (d.contains('hujan')) return Icons.water_drop;
  if (d.contains('kabur') ||
      d.contains('kabut') ||
      d.contains('asap')) {
    return Icons.foggy;
  }
  if (d.contains('berawan tebal')) return Icons.cloud;
  if (d.contains('cerah berawan')) {
    return night ? Icons.nights_stay : Icons.cloud_queue;
  }
  if (d.contains('berawan')) return Icons.cloud;
  if (d.contains('cerah')) return night ? Icons.nightlight_round : Icons.wb_sunny;
  return Icons.cloud_queue;
}

/// Matahari = amber (sesuai desain); kondisi lain memakai warna [other].
Color weatherIconColor(String desc,
    {required bool night, required Color other}) {
  final d = desc.toLowerCase();
  final sunny = d.contains('cerah') && !d.contains('hujan');
  return (sunny && !night) ? const Color(0xFFF59E0B) : other;
}
