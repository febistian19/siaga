import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/bmkg_clients.dart';
import 'gempa_repository.dart';
import 'models/earthquake.dart';

final tewsDioProvider = Provider<Dio>((ref) => createTewsDio());

final gempaRepositoryProvider = Provider<GempaRepository>(
  (ref) => GempaRepository(ref.watch(tewsDioProvider)),
);

/// Gempa paling baru (satu kejadian). Dipakai juga di Beranda nanti.
final latestQuakeProvider = FutureProvider<Earthquake>((ref) async {
  final list = await ref.watch(gempaRepositoryProvider).latest();
  if (list.isEmpty) throw Exception('Data gempa terbaru kosong');
  return list.first;
});

final m5QuakesProvider = FutureProvider<List<Earthquake>>(
  (ref) => ref.watch(gempaRepositoryProvider).m5(),
);

final feltQuakesProvider = FutureProvider<List<Earthquake>>(
  (ref) => ref.watch(gempaRepositoryProvider).felt(),
);

/// Tab "Terbaru": gabungan gempa terbaru + M 5.0+ + dirasakan,
/// tanpa duplikat, diurutkan dari yang paling baru.
final recentQuakesProvider = FutureProvider<List<Earthquake>>((ref) async {
  final repo = ref.watch(gempaRepositoryProvider);

  // Satu sumber yang gagal tidak membatalkan yang lain.
  Future<List<Earthquake>> safe(Future<List<Earthquake>> f) =>
      f.catchError((_) => <Earthquake>[]);

  final results = await Future.wait([
    safe(repo.latest()),
    safe(repo.m5()),
    safe(repo.felt()),
  ]);

  final byTime = <int, Earthquake>{};
  for (final list in results) {
    for (final q in list) {
      byTime.putIfAbsent(q.time.millisecondsSinceEpoch, () => q);
    }
  }
  if (byTime.isEmpty) throw Exception('Data gempa tidak tersedia');

  return byTime.values.toList()..sort((a, b) => b.time.compareTo(a.time));
});
