import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/equipment.dart';

typedef PendingOp = Map<String, dynamic>;

class LocalStorageService {
  static const _cacheKey = 'equipment_cache_v1';
  static const _pendingKey = 'equipment_pending_ops_v1';

  Future saveCache(List items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toSupabaseJson()).toList());
    await prefs.setString(_cacheKey, encoded);
  }

  Future<List> loadCache() async {
final prefs = await SharedPreferences.getInstance();
final raw = prefs.getString(_cacheKey);
if (raw == null || raw.isEmpty) return [];

final decoded = jsonDecode(raw) as List<dynamic>;
return decoded
    .map((item) => Equipment.fromJson(item as PendingOp))
    .toList();
}

  /// Setiap antrean berbentuk Map:
/// - {'type': 'create', 'data': equipment.toSupabaseJson()}
/// - {'type': 'delete', 'id': equipmentId}
Future<List> loadPendingOps() async {
final prefs = await SharedPreferences.getInstance();
final raw = prefs.getString(_pendingKey);
if (raw == null || raw.isEmpty) return [];

final decoded = jsonDecode(raw) as List<dynamic>;
return decoded
    .map((item) => PendingOp.from(item as Map))
    .toList();
}

Future savePendingOps(List ops) async {
final prefs = await SharedPreferences.getInstance();
await prefs.setString(_pendingKey, jsonEncode(ops));
}

Future addPendingOp(PendingOp op) async {
final ops = await loadPendingOps();
ops.add(op);
await savePendingOps(ops);
}

Future clearAll() async {
final prefs = await SharedPreferences.getInstance();
await prefs.remove(_cacheKey);
await prefs.remove(_pendingKey);
}
}