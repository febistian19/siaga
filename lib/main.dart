import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/prefs.dart';
import 'features/notifikasi/background_worker.dart';
import 'features/notifikasi/notif_prefs.dart';
import 'features/notifikasi/notification_service.dart';
import 'features/notifikasi/quake_checker.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final prefs = await SharedPreferences.getInstance();

  // Notifikasi gempa bersifat tambahan: kegagalan di sini tidak boleh
  // menghentikan aplikasi.
  try {
    await NotificationService.instance.init();
    await BackgroundWorker.init();
    if (prefs.getBool(NotifPrefs.enabled) ?? false) {
      await BackgroundWorker.schedule();
      // Cek sekali saat aplikasi dibuka, tanpa menunggu.
      unawaited(QuakeChecker.run().catchError((_) => 0));
    }
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const SiagaApp(),
    ),
  );
}
