import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/bmkg_clients.dart';
import '../lokasi/lokasi_providers.dart';
import '../lokasi/models/saved_location.dart';
import 'cuaca_repository.dart';
import 'models/weather.dart';

/// Lokasi bawaan kalau pengguna belum menyimpan lokasi: Gambir, Jakarta Pusat.
const kLokasiBawaanAdm4 = '31.71.01.1001';

final weatherDioProvider = Provider<Dio>((ref) => createWeatherDio());

final cuacaRepositoryProvider = Provider<CuacaRepository>(
  (ref) => CuacaRepository(ref.watch(weatherDioProvider)),
);

/// Prakiraan untuk lokasi utama pengguna. Otomatis diambil ulang saat
/// lokasi utama berganti (dipilih, dihapus, atau lokasi pertama disimpan).
final weatherProvider = FutureProvider<WeatherForecast>((ref) async {
  var saved = const <SavedLocation>[];
  try {
    saved = await ref.watch(savedLocationsProvider.future);
  } catch (_) {
    // Gagal membaca lokasi tersimpan: pakai lokasi bawaan.
  }
  final adm4 = primaryOf(saved)?.adm4 ?? kLokasiBawaanAdm4;
  return ref.watch(cuacaRepositoryProvider).fetch(adm4);
});
