import 'dart:convert';

import 'package:dio/dio.dart';

import 'models/weather.dart';

/// Prakiraan cuaca BMKG:
/// https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=<kode kelurahan>
///
/// Struktur:
/// { "lokasi": {...},
///   "data": [ { "lokasi": {...}, "cuaca": [ [titik, titik, ...], [...], [...] ] } ] }
/// "cuaca" berisi daftar per hari, tiap hari berisi titik per 3 jam.
class CuacaRepository {
  CuacaRepository(this._dio);
  final Dio _dio;

  Future<WeatherForecast> fetch(String adm4) async {
    final response = await _dio.get<String>(
      'prakiraan-cuaca',
      queryParameters: {'adm4': adm4},
    );
    final decoded = jsonDecode(response.data ?? '{}');
    if (decoded is! Map) throw const FormatException('Format cuaca tidak dikenal');

    final lokasiJson = decoded['lokasi'];
    var lokasiMap = <String, dynamic>{};
    if (lokasiJson is Map) {
      lokasiMap = Map<String, dynamic>.from(lokasiJson);
    }
    final location = WeatherLocation.fromJson(lokasiMap);

    final points = <WeatherPoint>[];
    final data = decoded['data'];
    if (data is List && data.isNotEmpty) {
      final first = data.first;
      Object? cuaca;
      if (first is Map) {
        cuaca = first['cuaca'];
      }
      if (cuaca is List) {
        for (final day in cuaca) {
          if (day is! List) continue;
          for (final item in day) {
            if (item is Map) {
              points.add(WeatherPoint.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      }
    }

    if (points.isEmpty) {
      throw Exception('Prakiraan cuaca tidak tersedia untuk lokasi ini');
    }
    points.sort((a, b) => a.utc.compareTo(b.utc));
    return WeatherForecast(
      location: location,
      points: points,
      fetchedAt: DateTime.now().toUtc(),
    );
  }
}
