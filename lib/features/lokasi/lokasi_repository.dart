import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/saved_location.dart';

/// Lokasi tersimpan: users/{uid}/lokasi/{kode adm4}
class LokasiRepository {
  LokasiRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('users').doc(_uid).collection('lokasi');

  // Saat offline, Firestore menahan Future penulisan sampai tersambung lagi.
  // Data tetap tersimpan lokal dan tampil di layar, jadi UI tidak perlu menunggu.
  static const _wait = Duration(seconds: 6);

  Stream<List<SavedLocation>> watch() => _col.snapshots().map((snap) {
        final list = snap.docs
            .map((d) => SavedLocation.fromMap(d.id, d.data()))
            .toList();
        list.sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));
        return list;
      });

  Future<void> add(SavedLocation loc) => _col
      .doc(loc.adm4)
      .set(loc.toMap())
      .timeout(_wait, onTimeout: () {});

  /// Satu lokasi menjadi utama, yang lain tidak.
  Future<void> setPrimary(String adm4) async {
    final snap = await _col.get();
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.update(d.reference, {'isPrimary': d.id == adm4});
    }
    await batch.commit().timeout(_wait, onTimeout: () {});
  }

  /// Hapus lokasi. Kalau yang dihapus adalah lokasi utama, lokasi lain
  /// (jika ada) otomatis menjadi lokasi utama.
  Future<void> remove(String adm4) async {
    final snap = await _col.get();
    final batch = _db.batch();
    var removedWasPrimary = false;
    String? nextId;
    for (final d in snap.docs) {
      if (d.id == adm4) {
        removedWasPrimary = d.data()['isPrimary'] == true;
        batch.delete(d.reference);
      } else {
        nextId ??= d.id;
      }
    }
    if (removedWasPrimary && nextId != null) {
      batch.update(_col.doc(nextId), {'isPrimary': true});
    }
    await batch.commit().timeout(_wait, onTimeout: () {});
  }
}
