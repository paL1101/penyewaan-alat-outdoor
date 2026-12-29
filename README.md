# Penyewaan Alat Outdoor (Flutter)

Aplikasi Flutter untuk mengelola inventaris penyewaan alat outdoor dan fotografi (data disimpan sementara di memori selama aplikasi berjalan).

## Fitur Utama (G1 — Fondasi)
- Menampilkan daftar inventaris alat dari `RentalService` (`ListView.builder`).
- Menambahkan alat baru melalui form (`AddEquipmentScreen`) dengan validasi input (nama wajib diisi, tarif wajib angka lebih dari 0 dan tidak menerima `NaN`/`Infinity`).
- Membuka detail alat (`EquipmentDetailScreen`) dengan navigasi konsisten.
- Tata letak responsif untuk ponsel potret, ponsel landscape, layar lebar/tablet (`ConstrainedBox`), dan skala teks sistem 150%.

## Struktur Folder
- `lib/models/` — model domain (`Equipment`, `CameraEquipment`, `Rental`, `exceptions`).
- `lib/services/rental_service.dart` — sumber data inventaris di memori dan operasi tambah alat.
- `lib/screens/` — layar `AddEquipmentScreen` dan `EquipmentDetailScreen`.
- `lib/main.dart` — titik masuk aplikasi dan layar daftar alat (`MyHomePage`).
- `bin/main.dart` — demo konsol Dart dari tugas P02 (arsip, opsional).

## Cara Menjalankan
```bash
flutter pub get
flutter run