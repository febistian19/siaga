import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/bmkg_clients.dart';
import '../gempa/gempa_repository.dart';
import '../gempa/models/earthquake.dart';
import 'notif_prefs.dart';
import 'notification_service.dart';

/// Mengecek BMKG dan mengirim notifikasi untuk gempa baru.
/// Berjalan di isolate utama maupun di pekerjaan latar belakang, jadi hanya
/// memakai kode Dart murni (tanpa Riverpod atau widget).
class QuakeChecker {
  QuakeChecker._();

  static Future<Map<int, Earthquake>> _fetchAll() async {
    final repo = GempaRepository(createTewsDio());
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
    return byTime;
  }

  /// Menjadikan gempa terbaru saat ini sebagai acuan, tanpa notifikasi.
  /// Dipanggil saat notifikasi dinyalakan supaya gempa lama tidak ikut dikirim.
  static Future<void> setBaseline() async {
    final all = await _fetchAll();
    if (all.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(NotifPrefs.lastSeenMs, all.keys.reduce(max));
  }

  /// Mengembalikan jumlah notifikasi yang dikirim, atau -1 kalau data BMKG
  /// tidak bisa diambil.
  static Future<int> run() async {
    final prefs = await SharedPreferences.getInstance();
    // Pekerjaan latar belakang membaca nilai terbaru dari isolate utama.
    await prefs.reload();
    if (!(prefs.getBool(NotifPrefs.enabled) ?? false)) return 0;

    final minMag =
        prefs.getDouble(NotifPrefs.minMagnitude) ?? NotifPrefs.defaultMinMagnitude;
    final lastSeen = prefs.getInt(NotifPrefs.lastSeenMs) ?? 0;

    final all = await _fetchAll();
    if (all.isEmpty) return -1;
    final newest = all.keys.reduce(max);

    // Belum ada acuan (mis. pengambilan data pertama gagal): jadikan acuan.
    if (lastSeen == 0) {
      await prefs.setInt(NotifPrefs.lastSeenMs, newest);
      return 0;
    }

    final fresh = all.values
        .where((q) =>
            q.time.millisecondsSinceEpoch > lastSeen && q.magnitude >= minMag)
        .toList()
      ..sort((a, b) => b.time.compareTo(a.time));

    await prefs.setInt(NotifPrefs.lastSeenMs, max(newest, lastSeen));

    var sent = 0;
    // Paling banyak 3 notifikasi per pengecekan.
    for (final q in fresh.take(3)) {
      await NotificationService.instance.showQuake(q);
      sent++;
    }
    return sent;
  }
}
