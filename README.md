# P02: Pemodelan Domain Penyewaan Alat

Tugas ini mengimplementasikan model domain untuk sistem penyewaan alat kegiatan alam terbuka (outdoor) dan perlengkapan fotografi menggunakan bahasa pemrograman Dart murni (tanpa framework UI/Flutter).

## 1. Domain & Gambaran Sistem

Sistem ini memodelkan proses operasional tempat rental perlengkapan. Entitas utama meliputi inventaris alat (`Equipment`, `CameraEquipment`) dan transaksi peminjaman (`Rental`). Sistem dirancang agar dapat mencegah keadaan yang tidak valid (*invalid state*) melalui validasi tipe data dan penegakan aturan bisnis internal.

## 2. Aturan Bisnis yang Ditegakkan

1. **Alat rusak tidak boleh disewakan**: Pembuatan transaksi sewa (`Rental.fromEquipment`) akan langsung menolak dan melempar `RentalException` apabila kondisi alat berstatus `damaged`.
2. **Pencegahan pengembalian ganda**: Transaksi yang statusnya sudah `returned` tidak dapat diproses kembali; jika dipanggil lagi akan memicu `RentalException`.
3. **Deteksi keterlambatan & kalkulasi denda otomatis**: Keterlambatan dihitung secara dinamis dari perbandingan tanggal jatuh tempo (`dueDate`) dengan waktu pengembalian (`returnDate` atau waktu saat ini). Keterlambatan secara otomatis mengubah status rental menjadi `overdue` dan mengenakan denda harian (Rp 10.000/hari).

## 3. Keputusan Desain Berorientasi Objek (OOP)

- **Hubungan Antar-Kelas**: Sistem memisahkan entitas fisik alat (`Equipment`) dengan entitas pencatatan transaksi (`Rental`). Pemisahan ini menjaga tanggung jawab masing-masing kelas tetap fokus (*single responsibility*).
- **Pewarisan (Inheritance)**: `CameraEquipment` mewarisi `Equipment` karena kamera pada dasarnya adalah alat sewa, namun memiliki karakteristik teknis khusus (resolusi `megapixels` dan jenis lensa `lensType`). Pendekatan ini lebih bersih daripada menumpuk atribut kamera sebagai field opsional pada kelas umum `Equipment`.
- **Mixin `Trackable`**: Digunakan bersama oleh `Equipment` dan `Rental` untuk mencatat riwayat perubahan status (misalnya pencatatan saat kondisi alat berubah rusak atau saat rental selesai dikembalikan). Keduanya tidak memiliki hubungan hierarki keluarga, sehingga mixin menjadi solusi yang tepat untuk berbagi fungsi logging.
- **Enum (`EquipmentCondition` & `RentalStatus`)**: Digunakan untuk memastikan status alat dan transaksi hanya memiliki nilai terbatas yang telah terdefinisi, mencegah kesalahan penulisan (*typo*) atau status liar jika memakai tipe `String`.
- **Penerapan Null Safety**: Field `notes` pada `Equipment` bersifat nullable karena tidak semua alat membutuhkan catatan khusus. Field `lensType` pada `CameraEquipment` nullable untuk merepresentasikan kamera *body-only*. Pada `Rental`, `returnDate` dibiarkan null selama penyewaan masih berlangsung aktif.
- **Custom Exception (`RentalException`)**: Pelanggaran aturan sewa (seperti menyewa alat rusak atau transaksi ganda) merupakan anomali domain penting yang harus menghentikan alur program secara tegas, bukan sekadar mengembalikan nilai `false` atau `null`.

## 4. Keputusan Pemodelan yang Sempat Diragukan

Pada perancangan awal, sempat muncul keraguan apakah kelas `Rental` sebaiknya menyimpan referensi objek `Equipment` secara utuh atau hanya menyimpan data *snapshot* berupa `equipmentId` dan `equipmentName`.

Akhirnya diputuskan untuk menyimpan `equipmentId`, `equipmentName`, dan tarif harian secara independen di dalam objek `Rental`. Pertimbangannya:
1. Menghindari ketergantungan siklik (*circular reference*) saat serialisasi ke JSON.
2. Catatan transaksi sewa tetap akurat merepresentasikan harga dan kondisi pada saat akad sewa terjadi, meskipun data master alat di kemudian hari mengalami perubahan tarif atau perubahan nama.
3. Factory `Rental.fromEquipment()` tetap menerima objek `Equipment` asli saat inisialisasi agar validasi ketersediaan alat tetap dapat ditegakkan di satu pintu masuk.

## 5. Cara Menjalankan

Verifikasi kode (pastikan 0 warning):
```bash
dart analyze
```

Menjalankan program demo konsol:
```bash
dart run bin/main.dart
```
==============================================================
## P03 — Flutter Mini App ##

### Tentang Aplikasi

Aplikasi ini membantu pengguna melihat inventaris alat outdoor, membuka detail alat, dan menambahkan alat baru. Data alat menggunakan model `Equipment` dari P02 dan disimpan di memori selama aplikasi berjalan.

### Fitur

- Daftar alat ditampilkan dari data menggunakan `ListView.builder`.
- Pengguna dapat membuka detail alat dan kembali ke daftar menggunakan navigasi Flutter.
- Form tambah alat menerima nama, tarif harian, kondisi, dan catatan opsional.
- Nama dan tarif wajib diisi; tarif juga harus berupa angka.
- Alat yang berhasil ditambahkan langsung muncul di daftar.

### Bug yang Saya Temui

Saat pertama kali menjalankan `flutter analyze`, analyzer melaporkan bahwa `package:flutter/material.dart` tidak ditemukan dan `runApp` tidak dikenal. Saya menelusuri pesan error tersebut dan memeriksa `pubspec.yaml`. Proyek masih menggunakan konfigurasi Dart biasa, sehingga dependency Flutter belum terdaftar. Saya memperbarui konfigurasi `pubspec.yaml` agar memasukkan dependency Flutter, lalu menjalankan `flutter pub get`. Setelah itu, analyzer menunjukkan dua error terkait fitur dot-shorthands dan batas versi SDK. Saya menaikkan batas SDK sesuai pesan analyzer, menjalankan `flutter pub get` lagi, lalu memeriksa ulang dengan `flutter analyze` sampai hasilnya `No issues found`.

### Menjalankan Aplikasi Flutter

```bash
flutter pub get
flutter run
```

Memeriksa kode:

```bash
flutter analyze
```
