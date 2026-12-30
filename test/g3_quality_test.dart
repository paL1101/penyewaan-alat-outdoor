import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:penyewaan_alat/models/equipment.dart';
import 'package:penyewaan_alat/providers/equipment_provider.dart';
import 'package:penyewaan_alat/screens/add_equipment.dart';
import 'package:penyewaan_alat/screens/equipment_detail.dart';
import 'package:penyewaan_alat/services/auth_service.dart';
import 'package:penyewaan_alat/services/equipment_api_service.dart';
import 'package:penyewaan_alat/services/local_storage_service.dart';

class FakeApiService extends EquipmentApiService {
  FakeApiService() : super(AuthService());

  final List<Equipment> serverItems = [];

  @override
  Future<List<Equipment>> fetchAll() async => List<Equipment>.from(serverItems);

  @override
  Future<void> create(Equipment equipment) async {
    serverItems.insert(0, equipment);
  }

  @override
  Future<void> delete(String id) async {
    serverItems.removeWhere((e) => e.id == id);
  }
}

class FakeLocalStorage extends LocalStorageService {
  List<Equipment> cache = [];
  List<PendingOp> pending = [];

  @override
  Future<void> saveCache(List<dynamic> items) async {
    cache = List<Equipment>.from(items);
  }

  @override
  Future<List<Equipment>> loadCache() async => List<Equipment>.from(cache);

  @override
  Future<List<PendingOp>> loadPendingOps() async => List<PendingOp>.from(pending);

  @override
  Future<void> savePendingOps(List<dynamic> ops) async {
    pending = ops.map((e) => PendingOp.from(e as Map)).toList();
  }

  @override
  Future<void> addPendingOp(PendingOp op) async {
    pending.add(op);
  }

  @override
  Future<void> clearAll() async {
    cache = [];
    pending = [];
  }
}

void main() {
  group('Unit Test Logika (4 test)', () {
    test('1. Alat rusak tidak dianggap tersedia (isAvailable == false)', () {
      final kompor = Equipment(
        id: 'EQ1',
        name: 'Kompor',
        dailyRate: 25000,
        condition: EquipmentCondition.damaged,
      );
      expect(kompor.isAvailable, isFalse);
    });

    test('2. fromJson mendukung format Supabase (daily_rate) dan lokal (dailyRate)', () {
      final fromSupabase = Equipment.fromJson({
        'id': 'EQ2',
        'name': 'Tenda 4P',
        'daily_rate': 75000,
        'condition': 'good',
        'notes': 'Lengkap',
      });
      final fromLegacy = Equipment.fromJson({
        'id': 'EQ3',
        'name': 'Matras',
        'dailyRate': 20000,
        'condition': 'fair',
        'notes': null,
      });

      expect(fromSupabase.dailyRate, 75000);
      expect(fromLegacy.dailyRate, 20000);
      expect(fromLegacy.condition, EquipmentCondition.fair);
    });

    test('3. Filter kondisi di EquipmentProvider hanya menampilkan alat yang sesuai', () async {
      final api = FakeApiService()
        ..serverItems.addAll([
          Equipment(id: '1', name: 'Tenda', dailyRate: 75000, condition: EquipmentCondition.good),
          Equipment(id: '2', name: 'Kompor', dailyRate: 25000, condition: EquipmentCondition.damaged),
        ]);
      final provider = EquipmentProvider(
        apiService: api,
        localStorage: FakeLocalStorage(),
      );

      await provider.loadInitialData();
      expect(provider.filteredItems.length, 2);

      provider.setFilter(EquipmentCondition.damaged);
      expect(provider.filteredItems.length, 1);
      expect(provider.filteredItems.first.name, 'Kompor');
    });

    test('4. totalAvailableDailyRate mengabaikan alat yang rusak', () async {
      final api = FakeApiService()
        ..serverItems.addAll([
          Equipment(id: '1', name: 'Tenda', dailyRate: 75000, condition: EquipmentCondition.good),
          Equipment(id: '2', name: 'Sleeping Bag', dailyRate: 35000, condition: EquipmentCondition.fair),
          Equipment(id: '3', name: 'Kompor Rusak', dailyRate: 25000, condition: EquipmentCondition.damaged),
        ]);
      final provider = EquipmentProvider(
        apiService: api,
        localStorage: FakeLocalStorage(),
      );

      await provider.loadInitialData();
      expect(provider.totalAvailableDailyRate, 110000);
    });
  });

  group('Widget Test Tampilan (2 test)', () {
    testWidgets('5. Form Tambah Alat menolak input kosong dan tarif negatif', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AddEquipmentScreen()),
      );

      // Submit kosong
      await tester.tap(find.text('Simpan alat'));
      await tester.pumpAndSettle();
      expect(find.text('Nama alat wajib diisi'), findsOneWidget);
      expect(find.text('Tarif wajib diisi'), findsOneWidget);

      // Isi nama dan tarif negatif
      await tester.enterText(find.byType(TextFormField).at(0), 'Tenda');
      await tester.enterText(find.byType(TextFormField).at(1), '-50000');
      await tester.ensureVisible(find.text('Simpan alat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan alat'));
      await tester.pumpAndSettle();
      expect(find.text('Tarif harus berupa angka lebih dari 0'), findsOneWidget);
    });

    testWidgets('6. Layar Detail menampilkan data alat dan tombol Hapus tersedia', (tester) async {
      final alat = Equipment(
        id: 'EQ99',
        name: 'Carrier 60L',
        dailyRate: 50000,
        condition: EquipmentCondition.good,
        notes: 'Lokasi: -6.88910, 109.67530',
      );

      await tester.pumpWidget(
        MaterialApp(home: EquipmentDetailScreen(equipment: alat)),
      );

      expect(find.text('Carrier 60L'), findsOneWidget);
      expect(find.text('Tarif: Rp 50000 / hari'), findsOneWidget);
      expect(find.text('Kondisi: Baik'), findsOneWidget);
      expect(find.text('Hapus alat'), findsOneWidget);
    });
  });
}