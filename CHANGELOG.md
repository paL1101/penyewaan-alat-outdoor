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

