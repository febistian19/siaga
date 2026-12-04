import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/bmkg_clients.dart';
import 'cuaca_repository.dart';
import 'models/weather.dart';

/// Lokasi bawaan: Gambir, Jakarta Pusat.
/// Di langkah Lokasi, nilai ini diganti dengan lokasi pilihan pengguna.
const kLokasiBawaanAdm4 = '31.71.01.1001';

final weatherAdm4Provider = StateProvider<String>((ref) => kLokasiBawaanAdm4);

final weatherDioProvider = Provider<Dio>((ref) => createWeatherDio());

final cuacaRepositoryProvider = Provider<CuacaRepository>(
  (ref) => CuacaRepository(ref.watch(weatherDioProvider)),
);

final weatherProvider = FutureProvider<WeatherForecast>((ref) {
  final adm4 = ref.watch(weatherAdm4Provider);
  return ref.watch(cuacaRepositoryProvider).fetch(adm4);
});
