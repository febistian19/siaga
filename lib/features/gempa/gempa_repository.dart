import 'dart:convert';

import 'package:dio/dio.dart';

import 'models/earthquake.dart';

/// Mengambil data gempa dari BMKG (data.bmkg.go.id/DataMKG/TEWS/).
///  - autogempa.json      : 1 gempa terbaru
///  - gempaterkini.json   : 15 gempa M 5.0+
///  - gempadirasakan.json : 15 gempa yang dirasakan
class GempaRepository {
  GempaRepository(this._dio);
  final Dio _dio;

  Future<List<Earthquake>> _fetch(String file) async {
    final response = await _dio.get<String>(file);
    final decoded = jsonDecode(response.data ?? '{}');

    // Struktur: { "Infogempa": { "gempa": ... } }
    // "gempa" berupa satu objek (autogempa) atau daftar (yang lain).
    Object? gempa;
    if (decoded is Map) {
      final info = decoded['Infogempa'];
      if (info is Map) {
        gempa = info['gempa'];
      }
    }

    final items = <Map<String, dynamic>>[];
    if (gempa is List) {
      for (final e in gempa) {
        if (e is Map) items.add(Map<String, dynamic>.from(e));
      }
    } else if (gempa is Map) {
      items.add(Map<String, dynamic>.from(gempa));
    }

    return items.map(Earthquake.fromJson).toList();
  }

  Future<List<Earthquake>> latest() => _fetch('autogempa.json');
  Future<List<Earthquake>> m5() => _fetch('gempaterkini.json');
  Future<List<Earthquake>> felt() => _fetch('gempadirasakan.json');
}
