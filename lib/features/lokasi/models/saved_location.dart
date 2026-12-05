/// Lokasi yang disimpan pengguna di Firestore:
/// users/{uid}/lokasi/{kode adm4}
class SavedLocation {
  const SavedLocation({
    required this.adm4,
    required this.desa,
    required this.kecamatan,
    required this.kotkab,
    required this.provinsi,
    required this.isPrimary,
    required this.createdAtMs,
  });

  final String adm4;
  final String desa;
  final String kecamatan;
  final String kotkab;
  final String provinsi;
  final bool isPrimary;
  final int createdAtMs;

  /// "Kec. Menteng, Kota Adm. Jakarta Pusat"
  String get subjudul => 'Kec. $kecamatan, $kotkab';

  factory SavedLocation.fromMap(String id, Map<String, dynamic> m) {
    String s(dynamic v) => v?.toString() ?? '';
    final created = m['createdAtMs'];
    return SavedLocation(
      adm4: id,
      desa: s(m['desa']),
      kecamatan: s(m['kecamatan']),
      kotkab: s(m['kotkab']),
      provinsi: s(m['provinsi']),
      isPrimary: m['isPrimary'] == true,
      createdAtMs: (created is num) ? created.toInt() : 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'desa': desa,
        'kecamatan': kecamatan,
        'kotkab': kotkab,
        'provinsi': provinsi,
        'isPrimary': isPrimary,
        'createdAtMs': createdAtMs,
      };
}
