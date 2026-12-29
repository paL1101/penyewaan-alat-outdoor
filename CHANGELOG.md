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

