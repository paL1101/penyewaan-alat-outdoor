# Penyewaan Alat Outdoor (Flutter)

Aplikasi Flutter untuk mengelola inventaris penyewaan alat outdoor dan fotografi menggunakan backend **Supabase REST API** (`package:http`), autentikasi aman, serta dukungan mode *offline* (cache lokal & antrean sinkronisasi).

## Fitur Utama (G1 — Fondasi)
- Menampilkan daftar inventaris alat dari `RentalService` (`ListView.builder`).
- Menambahkan alat baru melalui form (`AddEquipmentScreen`) dengan validasi input (nama wajib diisi, tarif wajib angka lebih dari 0 dan tidak menerima `NaN`/`Infinity`).
- Membuka detail alat (`EquipmentDetailScreen`) dengan navigasi konsisten.
- Tata letak responsif untuk ponsel potret, ponsel landscape, layar lebar/tablet (`ConstrainedBox`), dan skala teks sistem 150%.

## Fitur Utama (G2 — Data & Offline)
- Autentikasi REST (`Daftar`, `Masuk`, `Keluar`) dengan token tersimpan aman di `flutter_secure_storage` (tetap login saat aplikasi dibuka ulang).
- CRUD inventaris alat (`GET`, `POST`, `DELETE`) lewat HTTP biasa ke `/rest/v1/equipment` tanpa SDK Supabase.
- Cache lokal & antrean perubahan offline menggunakan `shared_preferences`.
- Pembedaan 3 jenis error: `NetworkException` (tidak ada jaringan), `UnauthorizedException` (sesi kedaluwarsa / HTTP 401), dan `ServerRejectedException` (data ditolak server).

## Fitur Utama (G3 — Arsitektur & Kualitas)
- State terpusat menggunakan `Provider` (`EquipmentProvider` / `ChangeNotifier`) untuk daftar alat, filter kondisi (`Semua`, `Baik`, `Cukup`, `Rusak`), total tarif alat tersedia, status loading, banner offline/error, dan antrean sinkronisasi.
- 2 fitur perangkat terintegrasi ke alur tambah & detail alat: **Kamera/Galeri** (`image_picker`, lengkap dengan preview foto) dan **Lokasi GPS** (`geolocator`) dengan penanganan izin ditolak, dicabut, dan perangkat tidak mendukung tanpa *crash*.
- 6 automated test bermakna (`test/g3_quality_test.dart`): 4 unit test logika dan 2 widget test.

## Struktur Folder
- `bin/main.dart` — demo konsol Dart dari tugas P02 (arsip, opsional).

- `lib/config/app_config.dart` — membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari `--dart-define`.

- `lib/models/` — model domain (`Equipment`, `CameraEquipment`, `Rental`, `exceptions`).

- `lib/providers/equipment_provider.dart` — state terpusat aplikasi (`ChangeNotifier`).

- `lib/screens/` — layar `LoginScreen`, `AddEquipmentScreen`, dan `EquipmentDetailScreen`.

- `lib/services/` — `auth_service.dart` (Auth REST), `equipment_api_service.dart` (CRUD REST) `local_storage_service.dart` (cache & antrean offline).
- `lib/services/device_feature_service.dart` — wrapper aman untuk kamera/galeri dan lokasi GPS.
- `lib/services/rental_service.dart` — sumber data inventaris di memori dan operasi tambah alat.

- `lib/main.dart` — titik masuk aplikasi, `AuthGate`, dan layar daftar alat (`MyHomePage`).

- `test/g3_quality_test.dart` — 4 unit test logika dan 2 widget test.

## Cara Menjalankan
1. Buat file `.env.json` di root proyek (sudah diabaikan oleh `.gitignore`):
   ```json
   {
     "SUPABASE_URL": "https://PROJECT_ID.supabase.co",
     "SUPABASE_ANON_KEY": "PUBLISHABLE_KEY_ANDA"
   }
   ```
2. Pasang dependency dan jalankan aplikasi:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=.env.json
   ```
   Untuk Chrome (Web), gunakan port tetap agar token dan cache tetap tersimpan saat refresh:
   ```bash
   flutter run -d chrome --web-port=5000 --dart-define-from-file=.env.json
   ```

Memeriksa kode:
```bash
flutter analyze
```
Menjalankan automated test:
```bash
flutter test
```