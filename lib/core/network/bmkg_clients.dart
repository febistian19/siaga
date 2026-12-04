import 'package:dio/dio.dart';

/// Data gempa BMKG (berkas JSON statis).
/// Dibaca sebagai teks lalu di-decode sendiri, supaya tetap aman walaupun
/// server tidak mengirim header Content-Type: application/json.
Dio createTewsDio() => Dio(
      BaseOptions(
        baseUrl: 'https://data.bmkg.go.id/DataMKG/TEWS/',
        responseType: ResponseType.plain,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

/// API prakiraan cuaca BMKG (dipakai di langkah Cuaca).
Dio createWeatherDio() => Dio(
      BaseOptions(
        baseUrl: 'https://api.bmkg.go.id/publik/',
        responseType: ResponseType.plain,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
