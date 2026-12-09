import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'quake_checker.dart';

const _uniqueName = 'siaga-cek-gempa';
const _taskName = 'cekGempaBaru';

/// Titik masuk pekerjaan latar belakang (berjalan di isolate terpisah).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await QuakeChecker.run();
    } catch (_) {
      // Kegagalan sesaat diabaikan; jadwal berikutnya tetap berjalan.
    }
    return true;
  });
}

/// Pengecekan gempa berkala. Android membatasi pekerjaan berkala paling
/// cepat 15 menit dan dapat menundanya (mode hemat daya), jadi ini bukan
/// peringatan real-time.
class BackgroundWorker {
  BackgroundWorker._();

  static Future<void> init() => Workmanager().initialize(callbackDispatcher);

  static Future<void> schedule() => Workmanager().registerPeriodicTask(
        _uniqueName,
        _taskName,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
      );

  static Future<void> cancel() => Workmanager().cancelByUniqueName(_uniqueName);
}
