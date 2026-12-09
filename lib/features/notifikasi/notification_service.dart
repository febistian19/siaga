import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../gempa/models/earthquake.dart';

/// Pembungkus flutter_local_notifications. Dipakai dari aplikasi (isolate
/// utama) maupun dari pekerjaan latar belakang, jadi tidak bergantung pada
/// Riverpod atau UI.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channelId = 'gempa_baru';
  static const _channelName = 'Gempa baru';
  static const _channelDesc = 'Pemberitahuan gempa baru dari BMKG';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  /// Android 13+ menampilkan dialog izin. Versi lebih lama langsung true.
  Future<bool> requestPermission() async {
    await init();
    return (await _android?.requestNotificationsPermission()) ?? false;
  }

  Future<bool> isPermitted() async {
    await init();
    return (await _android?.areNotificationsEnabled()) ?? false;
  }

  Future<void> showQuake(Earthquake q) async {
    await init();
    // ID berasal dari waktu gempa: gempa yang sama tidak membuat notifikasi ganda.
    final id = (q.time.millisecondsSinceEpoch ~/ 1000) & 0x7FFFFFFF;
    await _plugin.show(
      id: id,
      title: 'Gempa M ${q.magnitudeText} • ${q.jamPendek}',
      body: '${q.wilayah}. Kedalaman ${q.depthKm} km.',
      notificationDetails: _details,
      payload: 'gempa',
    );
  }

  Future<void> showTest() async {
    await init();
    await _plugin.show(
      id: 1,
      title: 'Notifikasi uji Siaga',
      body: 'Jika kamu membaca ini, notifikasi gempa berfungsi di perangkatmu.',
      notificationDetails: _details,
      payload: 'uji',
    );
  }
}
