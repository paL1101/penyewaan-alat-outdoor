## gate-3

### Ringkasan Fitur
- Pengelolaan state terpusat menggunakan `Provider` (`EquipmentProvider` / `ChangeNotifier`) untuk daftar alat, filter kondisi (`Semua`, `Baik`, `Cukup`, `Rusak`), total tarif alat tersedia, status loading, banner offline/error, dan antrean sinkronisasi.
- 2 fitur perangkat terintegrasi ke alur tambah alat (`AddEquipmentScreen`): **Kamera/Galeri** (`image_picker`) untuk melampirkan foto kondisi alat dan **Lokasi GPS** (`geolocator`) untuk mencatat koordinat lokasi penyimpanan alat, masing-masing menangani izin ditolak, izin dicabut dari pengaturan, dan perangkat tidak mendukung tanpa crash.
- 6 automated test bermakna (`test/g3_quality_test.dart`): 4 unit test logika (`isAvailable`, parsing `fromJson`, filter kondisi, kalkulasi `totalAvailableDailyRate`) dan 2 widget test (`AddEquipmentScreen` validasi kosong/tarif negatif dan tampilan `EquipmentDetailScreen`). Telah dibuktikan test #4 gagal (`Expected 110000, Actual 135000.0`) saat filter `isAvailable` sengaja dihapus, lalu kembali 6/6 lulus setelah dikembalikan.

### Keputusan Arsitektur
- **Yang dipilih**: `Provider` dengan `ChangeNotifier` (`EquipmentProvider`) yang menerima `EquipmentApiService` dan `LocalStorageService` melalui constructor (sehingga mudah diganti *fake service* saat unit test). `setState` yang tersisa hanya untuk state lokal satu widget (mode login/register, dropdown kondisi, feedback tombol fitur perangkat).
- **Yang ditolak**: `BLoC` dan `Riverpod` belum dipilih untuk skala aplikasi saat ini (4 layar) karena menambah *boilerplate* dan kompleksitas struktur yang tidak sebanding dengan ukuran proyek individu.
- **Jika aplikasi tumbuh 10× lipat**: saya akan memisahkan folder per fitur (`features/auth`, `features/equipment`, `features/rental`), memecah provider per domain (`AuthNotifier`, `EquipmentNotifier`, `RentalNotifier`), menerapkan interface repository abstrak + pagination/caching SQLite (`sqflite`), serta mempertimbangkan migrasi ke `Riverpod` agar manajemen dependency dan pembatasan *rebuild* antar fitur lebih aman.

### Deklarasi AI
- Menggunakan Gemini sebagai asisten diskusi untuk merancang `EquipmentProvider`, wrapper izin fitur perangkat (`DeviceFeatureService`), menyusun 6 test di `test/g3_quality_test.dart`, serta merapikan blok CHANGELOG. Seluruh kode diketik, dijalankan, dan diverifikasi langsung.
- **Saran AI yang ditolak**: pada tahap G2/G3 sempat ada opsi untuk memakai SDK `supabase_flutter` atau langsung menambah kolom SQL baru (`photo_path` dan `location`) di Supabase. Saran itu **saya tolak** karena: (1) aturan G2 melarang SDK yang menyembunyikan request HTTP, dan (2) menambah kolom baru berisiko memutus kompatibilitas skema/data lama serta memperpanjang setup backend yang tidak diminta G3. Sebagai gantinya, saya tetap memakai REST `package:http` murni dan menyimpan ringkasan lokasi serta nama file foto di field `notes` yang sudah ada.


## gate-2

### Ringkasan Fitur
- Autentikasi REST (`Daftar`, `Masuk`, `Keluar`) menggunakan Supabase Auth dengan token tersimpan aman di `flutter_secure_storage` (tetap login saat aplikasi ditutup dan dibuka ulang).
- CRUD inventaris alat (`GET`, `POST`, `DELETE`) langsung melalui HTTP (`package:http`) ke Supabase REST API `/rest/v1/equipment` tanpa SDK.
- Penyimpanan lokal (cache daftar alat + antrean perubahan offline) menggunakan `shared_preferences`.
- Tetap berfungsi saat mode pesawat: data lama terbaca dari cache, perubahan saat offline masuk antrean lokal dan disinkronkan saat online kembali.
- Pembedaan 3 jenis error: `NetworkException` (tidak ada jaringan), `UnauthorizedException` (HTTP 401 / sesi berakhir), dan `ServerRejectedException` (data ditolak server).

### Keputusan Teknis
- Menggunakan `package:http` secara langsung agar seluruh request HTTP, header `apikey`/`Authorization`, dan status error dikontrol eksplisit tanpa SDK Supabase.
- Menyimpan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` melalui `--dart-define-from-file=.env.json` (masuk `.gitignore`) sehingga tidak ada kunci API di dalam repo maupun riwayat commit.
- Menggunakan `typedef` (`PendingOp`, `JsonMap`, `HeaderMap`) untuk menjaga kerapian dan keamanan tipe data JSON/header.

### Deklarasi AI
- Menggunakan Gemini untuk memandu setup tabel/RLS Supabase, merancang pemisahan `AuthService`, `LocalStorageService`, `EquipmentApiService`, penanganan 3 jenis exception, dan penyusunan blok CHANGELOG G2. Seluruh kode diketik, dijalankan, dan diuji sendiri.


## g1

### Ringkasan Fitur
- Alur utama berjalan utuh di memori: melihat daftar alat outdoor, menambahkan alat baru, dan membuka detail alat.
- Navigasi konsisten pada 3 layar: `MyHomePage` (daftar), `AddEquipmentScreen` (form tambah), dan `EquipmentDetailScreen` (detail).
- Validasi form untuk mencegah masukan kosong, tarif nol/negatif, atau angka tidak hingga (`NaN`/`Infinity`).
- Tata letak aman di ponsel potret, ponsel landscape, layar lebar/tablet, dan skala teks 150%.

### Keputusan Teknis
- Memisahkan sumber data dari widget UI menggunakan `RentalService` (`lib/services/rental_service.dart`) melalui getter `inventory` (`List.unmodifiable`) dan method `addEquipment(...)`.
- Membatasi lebar konten dengan `ConstrainedBox(maxWidth: 720)` pada ketiga layar agar tetap nyaman dibaca di tablet atau jendela lebar.
- Menggunakan `SingleChildScrollView` pada `EquipmentDetailScreen` serta `ListView` pada daftar dan form untuk mencegah overflow saat orientasi landscape atau skala teks dinaikkan.

### Deklarasi AI
- Menggunakan Gemini sebagai asisten diskusi untuk meninjau kesesuaian kode terhadap syarat G1, memandu pemisahan `RentalService` dari UI, memperbaiki validasi tarif, serta merapikan layout responsif dan `CHANGELOG.md`. Seluruh perubahan kode diketik, dijalankan, dan diuji sendiri.

