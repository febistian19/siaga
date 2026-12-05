import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_providers.dart';
import 'lokasi_repository.dart';
import 'models/saved_location.dart';
import 'models/wilayah.dart';

/// Daftar seluruh wilayah, dibaca sekali dari aset lalu disimpan di memori.
final wilayahProvider = FutureProvider<WilayahIndex>((ref) async {
  final text = await rootBundle.loadString('assets/data/wilayah.txt');
  return WilayahIndex.parse(text);
});

final lokasiRepositoryProvider = Provider<LokasiRepository?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;
  return LokasiRepository(ref.watch(firestoreProvider), user.uid);
});

final savedLocationsProvider = StreamProvider<List<SavedLocation>>((ref) {
  final repo = ref.watch(lokasiRepositoryProvider);
  return repo?.watch() ?? Stream.value(const <SavedLocation>[]);
});

/// Lokasi utama: yang bertanda utama, atau yang pertama kalau belum ada tanda.
SavedLocation? primaryOf(List<SavedLocation> list) {
  for (final l in list) {
    if (l.isPrimary) return l;
  }
  return list.isEmpty ? null : list.first;
}
