/// Satu kejadian gempa dari data BMKG.
///
/// Nama field JSON BMKG: Tanggal, Jam, DateTime, Coordinates, Lintang, Bujur,
/// Magnitude, Kedalaman, Wilayah, Potensi, Dirasakan, Shakemap.
/// Tidak semua berkas punya semua field, jadi semuanya dibaca dengan toleran.
class Earthquake {
  const Earthquake({
    required this.time,
    required this.tanggal,
    required this.jam,
    required this.magnitude,
    required this.depthKm,
    required this.lat,
    required this.lon,
    required this.lintang,
    required this.bujur,
    required this.wilayah,
    this.potensi,
    this.dirasakan,
    this.shakemap,
  });

  final DateTime time; // UTC
  final String tanggal; // "04 Des 2026"
  final String jam; // "09:18:12 WIB"
  final double magnitude;
  final int depthKm;
  final double lat;
  final double lon;
  final String lintang; // "8.52 LS"
  final String bujur; // "116.06 BT"
  final String wilayah;
  final String? potensi;
  final String? dirasakan;
  final String? shakemap; // nama berkas, mis. 20261204091812.mmi.jpg

  /// "04 Des 2026" -> "4 Des 2026"
  String get tanggalPendek => tanggal.replaceFirst(RegExp(r'^0'), '');

  /// "09:18:12 WIB" -> "09:18 WIB"
  String get jamPendek =>
      jam.replaceFirstMapped(RegExp(r'^(\d{1,2}:\d{2}):\d{2}'), (m) => m[1]!);

  /// "4 Des 2026, 09:18:12 WIB"
  String get waktuLengkap => '$tanggalPendek, $jam';

  String get koordinat => '$lintang - $bujur';

  String get magnitudeText => magnitude.toStringAsFixed(1);

  /// Alamat gambar peta guncangan (shakemap).
  /// Jika BMKG tidak menyertakan nama berkas (daftar M 5.0+ dan Dirasakan),
  /// nama diturunkan dari waktu kejadian dalam WIB (asumsi: format yang sama
  /// dengan gempa terbaru). Kalau gambarnya tidak ada, layar detail
  /// menampilkan pesan pengganti.
  String get shakemapUrl {
    final name = (shakemap != null && shakemap!.isNotEmpty)
        ? shakemap!
        : _derivedShakemapName();
    return 'https://static.bmkg.go.id/$name';
  }

  String _derivedShakemapName() {
    final wib = time.toUtc().add(const Duration(hours: 7));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${wib.year}${two(wib.month)}${two(wib.day)}'
        '${two(wib.hour)}${two(wib.minute)}${two(wib.second)}.mmi.jpg';
  }

  factory Earthquake.fromJson(Map<String, dynamic> j) {
    String s(dynamic v) => v?.toString().trim() ?? '';
    String? opt(dynamic v) {
      final t = s(v);
      return t.isEmpty ? null : t;
    }

    final coords = s(j['Coordinates']).split(',');
    var lat = 0.0;
    var lon = 0.0;
    if (coords.length == 2) {
      lat = double.tryParse(coords[0].trim()) ?? 0;
      lon = double.tryParse(coords[1].trim()) ?? 0;
    }

    final depthMatch = RegExp(r'\d+').firstMatch(s(j['Kedalaman']));

    return Earthquake(
      time: DateTime.tryParse(s(j['DateTime']))?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      tanggal: s(j['Tanggal']),
      jam: s(j['Jam']),
      magnitude: double.tryParse(s(j['Magnitude']).replaceAll(',', '.')) ?? 0,
      depthKm: int.tryParse(depthMatch?.group(0) ?? '') ?? 0,
      lat: lat,
      lon: lon,
      lintang: s(j['Lintang']),
      bujur: s(j['Bujur']),
      wilayah: s(j['Wilayah']),
      potensi: opt(j['Potensi']),
      dirasakan: opt(j['Dirasakan']),
      shakemap: opt(j['Shakemap']),
    );
  }
}
