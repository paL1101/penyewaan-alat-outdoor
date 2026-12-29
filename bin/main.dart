import 'package:penyewaan_alat/models/camera_equipment.dart';
import 'package:penyewaan_alat/models/equipment.dart';
import 'package:penyewaan_alat/models/exceptions.dart';
import 'package:penyewaan_alat/models/rental.dart';
import 'package:penyewaan_alat/services/rental_service.dart';

void main() async {
  print('====================================================');
  print('    SISTEM MANAJEMEN PENYEWAAN ALAT OUTDOOR & KAMERA');
  print('====================================================\n');

  // --- 1. Pendataan Inventaris Alat ---
  print('--- 1. Pendataan Inventaris Alat ---');

  final tenda = Equipment(
    id: 'EQ01',
    name: 'Tenda Dome 4P',
    dailyRate: 75000,
    notes: 'Kapasitas 4 orang, waterproof 3000mm',
  );

  final matras = Equipment(
    id: 'EQ02',
    name: 'Matras Angin',
    dailyRate: 20000,
    // notes null karena tidak ada catatan khusus
  );

  // Pewarisan class CameraEquipment dari Equipment
  final kameraCanon = CameraEquipment(
    id: 'CAM01',
    name: 'Canon EOS R6',
    dailyRate: 250000,
    megapixels: 20,
    lensType: 'RF 24-105mm f/4L',
  );

  final kameraSonyBodyOnly = CameraEquipment(
    id: 'CAM02',
    name: 'Sony A7 IV',
    dailyRate: 220000,
    megapixels: 33,
    // lensType null merepresentasikan kamera body only
  );

  print('Daftar alat berhasil didaftarkan:');
  print('• $tenda');
  print('  Catatan: ${tenda.notes}');
  print('• $matras');
  print('  Catatan: ${matras.notes ?? "(tidak ada catatan)"}');
  print('• $kameraCanon');
  print('• $kameraSonyBodyOnly\n');

  // --- 2. Pembaruan Kondisi & Audit Log (Mixin Trackable) ---
  print('--- 2. Pembaruan Kondisi Alat & Riwayat (Trackable) ---');
  tenda.updateCondition(
    EquipmentCondition.damaged,
    note: 'Robek 5cm pada bagian pintu depan saat penyewaan terakhir',
  );

  print('Status tenda saat ini: ${tenda.condition.label}');
  print('Bisa disewakan? ${tenda.isAvailable ? "Ya" : "Tidak"}');
  print('Riwayat perubahan tenda:');
  for (final log in tenda.history) {
    print('  $log');
  }
  print('');

  // --- 3. Transaksi Penyewaan Alat ---
  print('--- 3. Pembuatan Transaksi Sewa ---');
  final rentalKamera = Rental.fromEquipment(
    id: 'RNT-101',
    equipment: kameraCanon,
    renterName: 'Rian Hidayat',
    startDate: DateTime.now().subtract(const Duration(days: 2)),
    dueDate: DateTime.now().add(const Duration(days: 3)),
  );

  print('Transaksi berhasil dibuat:');
  print('• ID Transaksi : ${rentalKamera.id}');
  print('• Penyewa      : ${rentalKamera.renterName}');
  print('• Alat         : ${rentalKamera.equipmentName}');
  print('• Status       : ${rentalKamera.status.label}');
  print('• Terlambat?   : ${rentalKamera.isOverdue ? "Ya" : "Tidak"}');
  print('• Estimasi Biaya : Rp ${rentalKamera.calculateTotalCost().toInt()}\n');

  // --- 4. Penegakan Aturan Domain (RentalException) ---
  print('--- 4. Pengujian Pelanggaran Aturan Bisnis ---');

  // Kasus 4a: Menyewa alat yang kondisinya rusak
  print('[Uji 4a] Menyewa alat yang sedang rusak:');
  try {
    Rental.fromEquipment(
      id: 'RNT-102',
      equipment: tenda, // kondisi damaged
      renterName: 'Bima Satria',
      startDate: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 2)),
    );
  } on RentalException catch (e) {
    print('  -> Ditolak oleh sistem: $e');
  }

  // Kasus 4b: Mengembalikan transaksi rental yang sudah selesai
  print('\n[Uji 4b] Mengembalikan rental dua kali:');
  rentalKamera.processReturn();
  print('  -> Pengembalian pertama berhasil. Status: ${rentalKamera.status.label}');

  try {
    rentalKamera.processReturn(); // Pengembalian kedua
  } on RentalException catch (e) {
    print('  -> Ditolak oleh sistem: $e');
  }
  print('');

  // --- 5. Perhitungan Keterlambatan dan Denda ---
  print('--- 5. Simulasi Keterlambatan Pengembalian & Denda ---');
  final rentalTelat = Rental(
    id: 'RNT-999',
    equipmentId: 'EQ03',
    equipmentName: 'Kompor Ultralight',
    renterName: 'Dimas Prasetyo',
    startDate: DateTime.now().subtract(const Duration(days: 7)),
    dueDate: DateTime.now().subtract(const Duration(days: 2)), // Jatuh tempo 2 hari lalu
    dailyRate: 25000,
  );

  print('Data sewa: $rentalTelat');
  print('Status terlambat: ${rentalTelat.isOverdue}');

  // Proses pengembalian pada hari ini (terlambat 2 hari)
  rentalTelat.processReturn(actualReturnDate: DateTime.now());
  final totalSewa = rentalTelat.calculateTotalCost();
  final denda = rentalTelat.calculateLateFee();

  print('Status setelah dikembalikan: ${rentalTelat.status.label}');
  print('Biaya sewa dasar : Rp ${totalSewa.toInt()}');
  print('Denda keterlambatan (Rp 10.000/hari): Rp ${denda.toInt()}');
  print('Total bayar: Rp ${(totalSewa + denda).toInt()}\n');

  // --- 6. Serialisasi & Deserialisasi JSON ---
  print('--- 6. Uji Serialisasi Data (toJson & fromJson) ---');
  final cameraJson = kameraCanon.toJson();
  print('Hasil toJson CameraEquipment: $cameraJson');

  final cameraRestored = CameraEquipment.fromJson(cameraJson);
  print('Hasil fromJson: $cameraRestored');
  print('Validasi konsistensi data: ${cameraRestored.name == kameraCanon.name && cameraRestored.megapixels == kameraCanon.megapixels}\n');

  // --- 7. Simulasi Layanan Service Asinkron ---
  print('--- 7. Integrasi Service Asinkron ---');
  final service = RentalService();

  print('Memuat inventaris dari service...');
  final items = await service.fetchInventory();
  print('Berhasil memuat ${items.length} alat dari sistem:');
  for (final item in items) {
    print('  - [${item.id}] ${item.name} (${item.condition.label})');
  }

  print('\nMencoba mencari alat dengan ID yang tidak valid:');
  try {
    await service.findEquipment('ID_TIDAK_ADA');
  } on RentalException catch (e) {
    print('  -> Exception tertangkap: $e');
  }

  print('\nMembuat transaksi sewa baru lewat service:');
  final sewaBaru = await service.createRental(
    rentalId: 'RNT-202',
    equipmentId: 'CAM01',
    renterName: 'Indah Permata',
    rentalDays: 4,
  );
  print('Transaksi baru tersimpan: $sewaBaru');

  print('\n====================================================');
  print('            SELURUH DEMO SELESAI DIJALANKAN');
  print('====================================================');
}
