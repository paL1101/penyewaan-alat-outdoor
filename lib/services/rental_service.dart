import '../models/camera_equipment.dart';
import '../models/equipment.dart';
import '../models/exceptions.dart';
import '../models/rental.dart';

class RentalService {
  final List<Equipment> _inventory = [
    Equipment(
      id: 'EQ01',
      name: 'Tenda Dome 4-Person',
      dailyRate: 75000,
      notes: 'Lengkap dengan flysheet dan frame cadangan',
    ),
    CameraEquipment(
      id: 'CAM01',
      name: 'Canon EOS R6 Mark II',
      dailyRate: 250000,
      megapixels: 24,
      lensType: 'RF 24-70mm f/2.8L',
    ),
    Equipment(
      id: 'EQ02',
      name: 'Sleeping Bag Extreme -5C',
      dailyRate: 35000,
      condition: EquipmentCondition.fair,
      notes: 'Resleting kantong sedikit seret',
    ),
    CameraEquipment(
      id: 'CAM02',
      name: 'Sony A7 IV',
      dailyRate: 220000,
      megapixels: 33,
      // lensType sengaja kosong (body only)
    ),
    Equipment(
      id: 'EQ03',
      name: 'Kompor Portabel Ultralight',
      dailyRate: 25000,
      condition: EquipmentCondition.damaged,
      notes: 'Pemantik api otomatis macet',
    ),
  ];

  final List<Rental> _rentals = [];

  // Mengambil daftar inventaris alat secara sinkron untuk UI
  List<Equipment> get inventory => List.unmodifiable(_inventory);

  // Menambahkan alat baru ke inventaris di memori
  void addEquipment(Equipment equipment) {
    _inventory.add(equipment);
  }

  // Mengambil daftar inventaris alat secara asinkron
  Future<List<Equipment>> fetchInventory() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_inventory);
  }

  // Mengambil daftar transaksi sewa yang sedang aktif
  Future<List<Rental>> fetchActiveRentals() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _rentals.where((r) => r.status != RentalStatus.returned).toList();
  }

  // Mencari alat berdasarkan ID
  Future<Equipment> findEquipment(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final result = _inventory.where((item) => item.id == id);
    if (result.isEmpty) {
      throw RentalException('Alat dengan ID "$id" tidak ditemukan di inventaris.');
    }
    return result.first;
  }

  // Membuat transaksi sewa baru dan menyimpannya
  Future<Rental> createRental({
    required String rentalId,
    required String equipmentId,
    required String renterName,
    required int rentalDays,
  }) async {
    final equipment = await findEquipment(equipmentId);

    final now = DateTime.now();
    final rental = Rental.fromEquipment(
      id: rentalId,
      equipment: equipment,
      renterName: renterName,
      startDate: now,
      dueDate: now.add(Duration(days: rentalDays)),
    );

    _rentals.add(rental);
    return rental;
  }
}
