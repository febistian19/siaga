import 'dart:convert';

/// "Kota Administrasi Jakarta Pusat" -> "Kota Adm. Jakarta Pusat"
/// "Kabupaten Badung" -> "Kab. Badung"
String namaRapi(String nama) => nama
    .replaceFirst('Kota Administrasi ', 'Kota Adm. ')
    .replaceFirst('Kabupaten ', 'Kab. ');

/// Satu wilayah. Kode memakai format BMKG/Kemendagri dengan titik:
///  11 (provinsi) -> 11.01 (kab/kota) -> 11.01.01 (kecamatan)
///  -> 11.01.01.2001 (kelurahan/desa = kode adm4 untuk API cuaca BMKG)
class Wilayah {
  const Wilayah(this.kode, this.nama);
  final String kode;
  final String nama;
}

/// Indeks seluruh wilayah Indonesia dari assets/data/wilayah.txt
/// (sumber: github.com/cahyadsn/wilayah, lisensi MIT, berdasarkan
/// Kepmendagri No 300.2.2-2138 Tahun 2025).
class WilayahIndex {
  WilayahIndex._(
    this._names,
    this._children,
    this.provinces,
    this._villages,
    this._villagesLower,
  );

  final Map<String, String> _names;
  final Map<String, List<Wilayah>> _children;
  final List<Wilayah> provinces;
  final List<Wilayah> _villages;
  final List<String> _villagesLower;

  /// Format tiap baris: kode|nama
  factory WilayahIndex.parse(String text) {
    final names = <String, String>{};
    final children = <String, List<Wilayah>>{};
    final provinces = <Wilayah>[];
    final villages = <Wilayah>[];
    final villagesLower = <String>[];

    for (final line in const LineSplitter().convert(text)) {
      final sep = line.indexOf('|');
      if (sep <= 0) continue;
      final kode = line.substring(0, sep);
      final nama = line.substring(sep + 1);
      final w = Wilayah(kode, nama);
      names[kode] = nama;

      final lastDot = kode.lastIndexOf('.');
      if (lastDot < 0) {
        provinces.add(w);
      } else {
        children.putIfAbsent(kode.substring(0, lastDot), () => []).add(w);
        // tiga titik = empat segmen = kelurahan/desa
        if (kode.split('.').length == 4) {
          villages.add(w);
          villagesLower.add(nama.toLowerCase());
        }
      }
    }
    return WilayahIndex._(names, children, provinces, villages, villagesLower);
  }

  List<Wilayah> children(String parentKode) =>
      _children[parentKode] ?? const [];

  String nameOf(String kode) => _names[kode] ?? '';

  Wilayah? byKode(String kode) {
    final n = _names[kode];
    return n == null ? null : Wilayah(kode, n);
  }

  /// Kode induk: "31.71.01.1001" -> "31.71.01" -> "31.71" -> "31"
  static String parentOf(String kode) {
    final i = kode.lastIndexOf('.');
    return i < 0 ? '' : kode.substring(0, i);
  }

  /// Cari kelurahan/desa berdasarkan nama (minimal 3 huruf).
  List<Wilayah> searchVillages(String query, {int limit = 40}) {
    final q = query.trim().toLowerCase();
    if (q.length < 3) return const [];
    final result = <Wilayah>[];
    for (var i = 0; i < _villages.length; i++) {
      if (_villagesLower[i].contains(q)) {
        result.add(_villages[i]);
        if (result.length >= limit) break;
      }
    }
    return result;
  }
}
