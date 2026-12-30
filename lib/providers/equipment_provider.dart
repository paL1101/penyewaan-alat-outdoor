import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/equipment.dart';
import '../models/exceptions.dart';
import '../services/auth_service.dart';
import '../services/equipment_api_service.dart';
import '../services/local_storage_service.dart';

class EquipmentProvider extends ChangeNotifier {
  final EquipmentApiService _apiService;
  final LocalStorageService _localStorage;

  EquipmentProvider({
    AuthService? authService,
    EquipmentApiService? apiService,
    LocalStorageService? localStorage,
  })  : _apiService = apiService ?? EquipmentApiService(authService ?? AuthService()),
        _localStorage = localStorage ?? LocalStorageService();

  List<Equipment> _items = [];
  EquipmentCondition? _filterCondition;
  bool _isLoading = false;
  int _pendingCount = 0;
  String? _bannerMessage;
  bool _isErrorBanner = false;
  bool _sessionExpired = false;

  List<Equipment> get items => List.unmodifiable(_items);
  EquipmentCondition? get filterCondition => _filterCondition;
  bool get isLoading => _isLoading;
  int get pendingCount => _pendingCount;
  String? get bannerMessage => _bannerMessage;
  bool get isErrorBanner => _isErrorBanner;
  bool get sessionExpired => _sessionExpired;

  /// Daftar alat yang sudah disaring berdasarkan filter kondisi
  List<Equipment> get filteredItems {
    if (_filterCondition == null) return items;
    return _items.where((e) => e.condition == _filterCondition).toList();
  }

  /// Total tarif harian dari alat yang sedang tersedia (tidak rusak)
  double get totalAvailableDailyRate {
    return _items
        .where((e) => e.isAvailable)
        .fold(0.0, (sum, e) => sum + e.dailyRate);
  }

  void setFilter(EquipmentCondition? condition) {
    _filterCondition = condition;
    notifyListeners();
  }

  void clearSessionExpiredFlag() {
    _sessionExpired = false;
  }

  Future<void> loadInitialData() async {
    final cached = await _localStorage.loadCache();
    final pending = await _localStorage.loadPendingOps();
    _items = List<Equipment>.from(cached);
    _pendingCount = pending.length;
    notifyListeners();

    await syncAndRefresh();
  }

  Future<void> syncAndRefresh() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _flushPendingOps();
      final remoteItems = await _apiService.fetchAll();
      await _localStorage.saveCache(remoteItems);
      final remaining = await _localStorage.loadPendingOps();

      _items = List<Equipment>.from(remoteItems);
      _pendingCount = remaining.length;
      _bannerMessage = null;
      _isErrorBanner = false;
    } on NetworkException catch (e) {
      final remaining = await _localStorage.loadPendingOps();
      _pendingCount = remaining.length;
      _bannerMessage =
          '${e.message} Menampilkan data lokal${_pendingCount > 0 ? ' ($_pendingCount perubahan menunggu sinkronisasi).' : '.'}';
      _isErrorBanner = false;
    } on UnauthorizedException {
      _sessionExpired = true;
    } on ServerRejectedException catch (e) {
      _bannerMessage = e.toString();
      _isErrorBanner = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _flushPendingOps() async {
    final ops = await _localStorage.loadPendingOps();
    if (ops.isEmpty) return;

    final remaining = <PendingOp>[];
    for (final op in ops) {
      try {
        if (op['type'] == 'create') {
          final data = PendingOp.from(op['data'] as Map);
          await _apiService.create(Equipment.fromJson(data));
        } else if (op['type'] == 'delete') {
          await _apiService.delete(op['id'] as String);
        }
      } on NetworkException {
        remaining.add(op);
      } on UnauthorizedException {
        await _localStorage.savePendingOps(ops);
        rethrow;
      } on ServerRejectedException {
        // Lewati operasi yang ditolak server agar antrean tidak macet
      }
    }
    await _localStorage.savePendingOps(remaining);
  }

  /// Mengembalikan pesan feedback untuk ditampilkan lewat SnackBar
  Future<String?> addEquipment(Equipment alatBaru) async {
    _items = [alatBaru, ..._items];
    notifyListeners();
    await _localStorage.saveCache(_items);

    try {
      await _apiService.create(alatBaru);
      return 'Alat tersimpan ke server.';
    } on NetworkException {
      await _localStorage.addPendingOp({
        'type': 'create',
        'data': alatBaru.toSupabaseJson(),
      });
      final pending = await _localStorage.loadPendingOps();
      _pendingCount = pending.length;
      _bannerMessage =
          'Offline: perubahan disimpan lokal ($_pendingCount menunggu dikirim).';
      _isErrorBanner = false;
      notifyListeners();
      return 'Tidak ada jaringan. Alat disimpan ke antrean offline.';
    } on UnauthorizedException {
      _sessionExpired = true;
      notifyListeners();
      return null;
    } on ServerRejectedException catch (e) {
      _items = _items.where((item) => item.id != alatBaru.id).toList();
      await _localStorage.saveCache(_items);
      notifyListeners();
      return e.toString();
    }
  }

  /// Mengembalikan pesan feedback untuk ditampilkan lewat SnackBar
  Future<String?> deleteEquipment(Equipment alat) async {
    _items = _items.where((item) => item.id != alat.id).toList();
    notifyListeners();
    await _localStorage.saveCache(_items);

    try {
      await _apiService.delete(alat.id);
      return 'Alat dihapus dari server.';
    } on NetworkException {
      await _localStorage.addPendingOp({
        'type': 'delete',
        'id': alat.id,
      });
      final pending = await _localStorage.loadPendingOps();
      _pendingCount = pending.length;
      _bannerMessage =
          'Offline: $_pendingCount perubahan menunggu sinkronisasi.';
      _isErrorBanner = false;
      notifyListeners();
      return 'Tidak ada jaringan. Penghapusan disimpan ke antrean offline.';
    } on UnauthorizedException {
      _sessionExpired = true;
      notifyListeners();
      return null;
    } on ServerRejectedException catch (e) {
      await syncAndRefresh();
      return e.toString();
    }
  }

  Future<void> clearLocalOnLogout() async {
    await _localStorage.clearAll();
    _items = [];
    _filterCondition = null;
    _pendingCount = 0;
    _bannerMessage = null;
    notifyListeners();
  }
}