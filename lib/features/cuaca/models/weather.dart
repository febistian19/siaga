import '../../../core/utils/date_helpers.dart';

double _num(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? fallback;
}

String _str(dynamic v) => v?.toString().trim() ?? '';

/// Lokasi prakiraan (tingkat kelurahan/desa, kode adm4).
class WeatherLocation {
  const WeatherLocation({
    required this.adm4,
    required this.desa,
    required this.kecamatan,
    required this.kotkab,
    required this.provinsi,
    required this.timezone,
  });

  final String adm4;
  final String desa;
  final String kecamatan;
  final String kotkab;
  final String provinsi;
  final String timezone; // mis. Asia/Jakarta

  /// "Kota Adm. Jakarta Pusat" -> "Jakarta Pusat"
  String get kotaSingkat => kotkab.replaceFirst('Kota Adm. ', '');

  /// "Gambir"
  String get judul => desa;

  /// "Kec. Gambir, Jakarta Pusat"
  String get subjudul => 'Kec. $kecamatan, $kotaSingkat';

  /// Selisih jam dari UTC untuk zona waktu lokasi.
  int get zonaOffsetJam {
    switch (timezone) {
      case 'Asia/Makassar':
        return 8;
      case 'Asia/Jayapura':
        return 9;
      default:
        return 7;
    }
  }

  /// WIB / WITA / WIT dari nama zona waktu.
  String get zona {
    switch (timezone) {
      case 'Asia/Makassar':
        return 'WITA';
      case 'Asia/Jayapura':
        return 'WIT';
      default:
        return 'WIB';
    }
  }

  factory WeatherLocation.fromJson(Map<String, dynamic> j) => WeatherLocation(
        adm4: _str(j['adm4']),
        desa: _str(j['desa']),
        kecamatan: _str(j['kecamatan']),
        kotkab: _str(j['kotkab']),
        provinsi: _str(j['provinsi']),
        timezone: _str(j['timezone']),
      );
}

/// Satu titik prakiraan (interval 3 jam).
class WeatherPoint {
  const WeatherPoint({
    required this.utc,
    required this.local,
    required this.temp,
    required this.cloud,
    required this.rain,
    required this.code,
    required this.desc,
    required this.windSpeed,
    required this.windFrom,
    required this.humidity,
    this.visibilityMeters,
    this.visibilityText,
  });

  final DateTime utc;
  final DateTime local; // jam setempat (hanya dipakai untuk tampilan)
  final int temp; // °C
  final int cloud; // tutupan awan, %
  final double rain; // curah hujan, mm
  final int code;
  final String desc; // mis. "Cerah Berawan"
  final double windSpeed; // km/jam
  final String windFrom; // arah asal angin, mis. "SE"
  final int humidity; // %
  final int? visibilityMeters;
  final String? visibilityText;

  bool get isNight => local.hour < 6 || local.hour >= 18;
  String get jam => formatHourMinute(local);

  /// "10 km", "8 km", atau null kalau BMKG tidak mengirim datanya.
  String? get visibilityLabel {
    final t = visibilityText;
    if (t != null && t.isNotEmpty) return t;
    final m = visibilityMeters;
    if (m == null) return null;
    final km = m / 1000;
    return km >= 10 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
  }

  factory WeatherPoint.fromJson(Map<String, dynamic> j) {
    final vs = j['vs'];
    final vsText = _str(j['vs_text']);
    return WeatherPoint(
      utc: DateTime.tryParse(_str(j['datetime']))?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      local: DateTime.tryParse(_str(j['local_datetime'])) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      temp: _num(j['t']).round(),
      cloud: _num(j['tcc']).round(),
      rain: _num(j['tp']),
      code: _num(j['weather']).round(),
      desc: _str(j['weather_desc']),
      windSpeed: _num(j['ws']),
      windFrom: _str(j['wd']),
      humidity: _num(j['hu']).round(),
      visibilityMeters: (vs is num) ? vs.round() : null,
      visibilityText: vsText.isEmpty ? null : vsText,
    );
  }
}

/// Ringkasan satu hari untuk daftar prakiraan 3 hari.
class DaySummary {
  const DaySummary({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.desc,
    required this.isToday,
  });

  final DateTime date;
  final int minTemp;
  final int maxTemp;
  final String desc;
  final bool isToday;

  /// "Hari Ini" atau "Jum, 4 Des"
  String get label =>
      isToday ? 'Hari Ini' : '${dayShort(date)}, ${formatDayMonth(date)}';
}

class WeatherForecast {
  const WeatherForecast({
    required this.location,
    required this.points,
    required this.fetchedAt,
  });

  final WeatherLocation location;
  final List<WeatherPoint> points; // urut waktu
  final DateTime fetchedAt; // UTC, kapan data diambil dari BMKG

  /// Jam pengambilan data menurut zona waktu lokasi, mis. "07:00".
  String get diperbaruiJam => formatHourMinute(
      fetchedAt.add(Duration(hours: location.zonaOffsetJam)));

  /// Titik terakhir yang waktunya sudah lewat = kondisi "saat ini".
  WeatherPoint? current(DateTime nowUtc) {
    if (points.isEmpty) return null;
    var result = points.first;
    for (final p in points) {
      if (p.utc.isAfter(nowUtc)) break;
      result = p;
    }
    return result;
  }

  /// Beberapa titik setelah "saat ini" untuk prakiraan per 3 jam.
  List<WeatherPoint> upcoming(DateTime nowUtc, {int count = 8}) {
    final cur = current(nowUtc);
    if (cur == null) return const [];
    final index = points.indexOf(cur);
    return points.skip(index + 1).take(count).toList();
  }

  /// Min/maks suhu hari ini (seluruh titik pada tanggal yang sama).
  ({int min, int max})? todayRange(DateTime nowUtc) {
    final cur = current(nowUtc);
    if (cur == null) return null;
    final same =
        points.where((p) => isSameDay(p.local, cur.local)).map((p) => p.temp);
    if (same.isEmpty) return null;
    return (
      min: same.reduce((a, b) => a < b ? a : b),
      max: same.reduce((a, b) => a > b ? a : b),
    );
  }

  List<DaySummary> days(DateTime nowUtc) {
    final cur = current(nowUtc);
    final groups = <String, List<WeatherPoint>>{};
    for (final p in points) {
      groups.putIfAbsent(dateKey(p.local), () => []).add(p);
    }

    final result = <DaySummary>[];
    for (final pts in groups.values) {
      final temps = pts.map((p) => p.temp);
      // Deskripsi hari = kondisi yang paling sering muncul di siang hari.
      final daytime = pts.where((p) => p.local.hour >= 6 && p.local.hour < 18);
      final source = daytime.isEmpty ? pts : daytime.toList();
      final counts = <String, int>{};
      for (final p in source) {
        counts[p.desc] = (counts[p.desc] ?? 0) + 1;
      }
      final desc = counts.entries
          .reduce((a, b) => a.value >= b.value ? a : b)
          .key;

      result.add(DaySummary(
        date: dateOnly(pts.first.local),
        minTemp: temps.reduce((a, b) => a < b ? a : b),
        maxTemp: temps.reduce((a, b) => a > b ? a : b),
        desc: desc,
        isToday: cur != null && isSameDay(pts.first.local, cur.local),
      ));
    }
    return result;
  }
}
