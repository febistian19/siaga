/// Kunci SharedPreferences untuk notifikasi gempa.
class NotifPrefs {
  NotifPrefs._();

  static const enabled = 'notif_enabled';
  static const minMagnitude = 'notif_min_magnitude';

  /// Waktu (ms, UTC) gempa terbaru yang sudah "dilihat". Hanya gempa yang
  /// lebih baru dari ini yang bisa memicu notifikasi, jadi tidak ada duplikat.
  static const lastSeenMs = 'notif_last_seen_ms';

  static const defaultMinMagnitude = 5.0;
  static const magnitudeOptions = [4.5, 5.0, 6.0];
}
