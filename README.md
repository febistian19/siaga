# Siaga — Info Gempa dan Cuaca Indonesia

**Informasi gempa dan cuaca, selalu siap.**
Aplikasi Android (Flutter) yang menampilkan gempa bumi terbaru dan prakiraan cuaca
sampai tingkat kelurahan, memakai data terbuka resmi BMKG.

> Siaga adalah proyek pembelajaran (Final Project Bootcamp Flutter Programmer Muda)
> dan **bukan aplikasi resmi BMKG**. Untuk informasi resmi dan peringatan dini,
> rujuk BMKG (bmkg.go.id).

- Pembuat: **Febi** (GitHub: [@febistian19](https://github.com/febistian19))
- Platform: Android · Package: `com.febi.siaga`
- Desain: dibuat dengan Google Stitch (12 layar, tema terang dan gelap)

---

## Fitur

| Fitur | Keterangan |
|---|---|
| Autentikasi | Daftar dan masuk dengan email/kata sandi atau akun Google (Firebase Auth) |
| Beranda | Sapaan, kartu cuaca lokasi utama, gempa terbaru, dan menu Layanan Cepat |
| Gempa | Tiga tab: **Terbaru**, **M 5.0+**, dan **Dirasakan**; tarik untuk menyegarkan |
| Detail Gempa | Peta lokasi pusat gempa, magnitudo, waktu, koordinat, kedalaman, potensi, daerah yang merasakan, peta guncangan resmi BMKG (bisa di-zoom), dan tombol **Bagikan** |
| Cuaca | Kondisi saat ini, prakiraan per 3 jam, prakiraan 3 hari, kelembapan, angin, tutupan awan, jarak pandang |
| Lokasi Saya | Pilih lokasi lewat pencarian nama atau bertahap (provinsi → kota/kabupaten → kecamatan → kelurahan); simpan beberapa lokasi dan tentukan **lokasi utama** |
| Notifikasi gempa | Pengecekan berkala di latar belakang dengan batas magnitudo pilihan (M 4.5+, 5.0+, 6.0+) |
| Tips Siaga | Panduan keselamatan gempa, tsunami, dan cuaca ekstrem; daftar periksa **Tas Siaga** (tersimpan di perangkat); nomor darurat yang bisa diketuk untuk menelepon |
| Profil | Data akun, jumlah lokasi tersimpan, mode gelap, tentang aplikasi, keluar |
| Mode gelap | Tema terang dan gelap mengikuti design system |

### Halaman (sesuai syarat tugas)

| Syarat tugas | Halaman di Siaga |
|---|---|
| Splash Screen / Get Started | Splash dan Onboarding 3 slide |
| Login / Register (Firebase) | Masuk dan Daftar |
| Home / Utama | Beranda |
| Halaman data API | Gempa (3 tab), Detail Gempa, Cuaca |
| Profile / About | Profil dan Tentang Siaga |
| Tambahan | Lokasi Saya, Tips Siaga |

---

## API yang digunakan

Siaga memakai **Data Terbuka BMKG** (data.bmkg.go.id). Tidak memerlukan API key.

| API | Alamat | Isi | Dipakai di |
|---|---|---|---|
| Gempa terbaru | `https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json` | 1 gempa terbaru | Beranda, Gempa (Terbaru), notifikasi |
| Gempa M 5.0+ | `https://data.bmkg.go.id/DataMKG/TEWS/gempaterkini.json` | 15 gempa M 5.0+ | Gempa (M 5.0+), notifikasi |
| Gempa dirasakan | `https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json` | 15 gempa yang dirasakan | Gempa (Dirasakan), notifikasi |
| Prakiraan cuaca | `https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4={kode}` | Prakiraan 3 hari per 3 jam untuk satu kelurahan/desa | Beranda, Cuaca |
| Peta guncangan | `https://static.bmkg.go.id/{nama berkas}` | Gambar shakemap | Detail Gempa |
| Peta dasar | `https://tile.openstreetmap.org/{z}/{x}/{y}.png` | Ubin peta OpenStreetMap | Detail Gempa |

`{kode}` adalah kode wilayah tingkat kelurahan/desa (adm4), contoh `31.71.01.1001` (Gambir, Jakarta Pusat).

**Layanan lain**

| Layanan | Dipakai untuk |
|---|---|
| Firebase Authentication | Masuk dan daftar (email/kata sandi, Google) |
| Cloud Firestore | Profil pengguna dan lokasi tersimpan |
| Aset lokal `assets/data/wilayah.txt` | Daftar wilayah Indonesia (38 provinsi, 514 kabupaten/kota, 7.285 kecamatan, 83.762 kelurahan/desa) untuk pemilih lokasi, tanpa internet |

### Struktur data Firestore

```
users/{uid}
  nama, email, createdAt
users/{uid}/lokasi/{kode adm4}
  desa, kecamatan, kotkab, provinsi, isPrimary, createdAtMs
```

Aturan keamanan: setiap pengguna hanya dapat membaca dan menulis datanya sendiri
(lihat `firestore.rules`).

### Penyimpanan lokal (SharedPreferences)

`onboarding_seen`, `theme_mode`, `notif_enabled`, `notif_min_magnitude`, `notif_last_seen_ms`, `tas_siaga_checked`

---

## Teknologi

- **Flutter** (Dart) — Android
- **Riverpod** — manajemen state
- **go_router** — navigasi, termasuk pengalihan otomatis berdasarkan status login
- **Dio** — permintaan HTTP ke API BMKG
- **Firebase** (Auth, Cloud Firestore)
- **flutter_local_notifications** dan **workmanager** — notifikasi gempa
- **url_launcher** — membuka aplikasi telepon dari daftar nomor darurat
- **flutter_map** dan **latlong2** — peta lokasi pusat gempa (ubin OpenStreetMap)
- **share_plus** — tombol Bagikan (menu bagikan Android)
- **google_fonts** (Plus Jakarta Sans) dan **material_symbols_icons** — tipografi dan ikon sesuai desain

### Struktur folder

```
lib/
├── core/        tema, router, klien HTTP, penyimpanan, utilitas tanggal
├── features/    splash, onboarding, auth, beranda, gempa, cuaca, lokasi, profile, notifikasi
├── shared/      widget bersama (loading, error, header)
└── shell/       bilah navigasi bawah (4 tab)
```

Setiap fitur dipisah menjadi model, repository (akses data), provider (state), dan halaman (UI).

---

## Cara menjalankan

Prasyarat: Flutter SDK (3.44 atau lebih baru), Android Studio dengan Android SDK dan
emulator, serta akun Firebase.

1. Salin repositori dan pasang paket:
   ```bash
   git clone https://github.com/febistian19/siaga.git
   cd siaga
   flutter pub get
   ```
2. Siapkan Firebase milikmu sendiri:
   - Buat proyek di [Firebase Console](https://console.firebase.google.com).
   - Aktifkan **Authentication** (Email/Password dan Google) dan **Cloud Firestore**.
   - Tempel isi `firestore.rules` di tab **Rules** Firestore, lalu **Publish**.
   - Hubungkan ke aplikasi:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
     (pilih proyekmu dan platform **android**; perintah ini membuat ulang `lib/firebase_options.dart` dan `android/app/google-services.json`).
   - Untuk **Google Sign-In**, daftarkan sidik jari SHA-1 debug di Project settings → app Android, lalu unduh ulang `google-services.json`.
3. Jalankan di emulator atau HP Android:
   ```bash
   flutter run
   ```

Catatan konfigurasi Android yang dipakai proyek ini: `compileSdk` 37, `minSdk` 24,
core library desugaring aktif (dibutuhkan paket notifikasi), dan izin `INTERNET`.

---

## Keterbatasan

- **Notifikasi gempa bukan real-time.** Dikirim lewat pengecekan berkala di perangkat
  (paling cepat sekitar tiap 15 menit) dan dapat tertunda oleh mode hemat baterai
  Android. Bukan sistem peringatan dini.
- **Peta guncangan** untuk gempa M 5.0+ dan Dirasakan tidak selalu tersedia, karena
  BMKG tidak menyertakan nama berkasnya pada daftar tersebut. Aplikasi menampilkan
  pesan pengganti jika gambar tidak ada.
- **Peta lokasi gempa** memerlukan internet untuk memuat ubin peta, dan memakai server
  ubin publik OpenStreetMap yang ditujukan untuk pemakaian ringan.
- **Tips Siaga** berisi panduan umum yang disarikan dari BMKG dan BNPB; nomor darurat
  dapat berbeda cakupannya antar daerah. Selalu ikuti arahan petugas setempat.
- **Cakupan cuaca** mengikuti data BMKG per kelurahan/desa; lokasi yang belum
  didukung akan menampilkan pesan gagal memuat.
- Hanya platform Android.

---

## Sumber data dan atribusi

- **Data gempa bumi dan prakiraan cuaca: BMKG** (Badan Meteorologi, Klimatologi, dan
  Geofisika) — Data Terbuka BMKG, data.bmkg.go.id. *Sumber: BMKG.*
- **Peta dasar:** © OpenStreetMap contributors (openstreetmap.org/copyright).
- **Panduan kesiapsiagaan:** BMKG (bmkg.go.id) dan BNPB (bnpb.go.id).
- **Daftar kode wilayah:** [cahyadsn/wilayah](https://github.com/cahyadsn/wilayah)
  (lisensi MIT), berdasarkan Kepmendagri No 300.2.2-2138 Tahun 2025.

## Rencana pengembangan

- Notifikasi *push* yang andal (membutuhkan layanan server)
- Cadangan data terakhir untuk mode offline
- Lokasi berdasarkan GPS
