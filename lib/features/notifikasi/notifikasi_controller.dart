import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/prefs.dart';
import 'background_worker.dart';
import 'notif_prefs.dart';
import 'notification_service.dart';
import 'quake_checker.dart';

class NotifState {
  const NotifState({
    required this.enabled,
    required this.minMagnitude,
    this.busy = false,
  });

  final bool enabled;
  final double minMagnitude;
  final bool busy;

  NotifState copyWith({bool? enabled, double? minMagnitude, bool? busy}) =>
      NotifState(
        enabled: enabled ?? this.enabled,
        minMagnitude: minMagnitude ?? this.minMagnitude,
        busy: busy ?? this.busy,
      );
}

final notifikasiProvider =
    NotifierProvider<NotifikasiController, NotifState>(NotifikasiController.new);

class NotifikasiController extends Notifier<NotifState> {
  @override
  NotifState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return NotifState(
      enabled: prefs.getBool(NotifPrefs.enabled) ?? false,
      minMagnitude:
          prefs.getDouble(NotifPrefs.minMagnitude) ?? NotifPrefs.defaultMinMagnitude,
    );
  }

  /// Menyalakan/mematikan notifikasi. Mengembalikan pesan kesalahan, atau
  /// null kalau berhasil.
  Future<String?> setEnabled(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = state.copyWith(busy: true);
    try {
      if (value) {
        final granted = await NotificationService.instance.requestPermission();
        if (!granted) {
          return 'Izin notifikasi ditolak. Aktifkan lewat Pengaturan HP > '
              'Aplikasi > Siaga > Notifikasi.';
        }
        await prefs.setBool(NotifPrefs.enabled, true);
        await prefs.remove(NotifPrefs.lastSeenMs);
        await QuakeChecker.setBaseline();
        await BackgroundWorker.schedule();
        state = state.copyWith(enabled: true);
      } else {
        await prefs.setBool(NotifPrefs.enabled, false);
        await BackgroundWorker.cancel();
        state = state.copyWith(enabled: false);
      }
      return null;
    } catch (_) {
      await prefs.setBool(NotifPrefs.enabled, false);
      state = state.copyWith(enabled: false);
      return 'Gagal mengatur notifikasi di perangkat ini.';
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> setMinMagnitude(double value) async {
    await ref.read(sharedPreferencesProvider).setDouble(NotifPrefs.minMagnitude, value);
    state = state.copyWith(minMagnitude: value);
  }

  /// Notifikasi contoh, untuk memastikan izin dan tampilan berfungsi.
  Future<String> sendTest() async {
    try {
      var ok = await NotificationService.instance.isPermitted();
      if (!ok) ok = await NotificationService.instance.requestPermission();
      if (!ok) return 'Izin notifikasi belum diberikan.';
      await NotificationService.instance.showTest();
      return 'Notifikasi uji dikirim.';
    } catch (_) {
      return 'Gagal mengirim notifikasi uji.';
    }
  }

  /// Menjalankan satu kali pengecekan seperti yang dilakukan di latar belakang.
  Future<String> checkNow() async {
    try {
      final n = await QuakeChecker.run();
      if (n < 0) return 'Gagal mengambil data BMKG. Periksa koneksi internet.';
      if (n == 0) {
        return 'Belum ada gempa baru di atas M ${state.minMagnitude} '
            'sejak pengecekan terakhir.';
      }
      return '$n notifikasi gempa dikirim.';
    } catch (_) {
      return 'Gagal memeriksa gempa baru.';
    }
  }
}
