enum EquipmentCondition {
  good('Baik'),
  fair('Cukup'),
  damaged('Rusak');

  final String label;
  const EquipmentCondition(this.label);
}

mixin Trackable {
  final List<String> _history = [];

  List<String> get history => List.unmodifiable(_history);

  void addLog(String message) {
    final now = DateTime.now();
    final timeStr =
        '${now.year}-${_pad(now.month)}-${_pad(now.day)} ${_pad(now.hour)}:${_pad(now.minute)}:${_pad(now.second)}';
    _history.add('[$timeStr] $message');
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}

class Equipment with Trackable {
  final String id;
  final String name;
  final double dailyRate;
  EquipmentCondition condition;
  String? notes;

  Equipment({
    required this.id,
    required this.name,
    required this.dailyRate,
    this.condition = EquipmentCondition.good,
    this.notes,
  }) {
    addLog('Alat terdaftar: $name (Kondisi: ${condition.label})');
  }

  bool get isAvailable => condition != EquipmentCondition.damaged;

  void updateCondition(EquipmentCondition newCondition, {String? note}) {
    final prevCondition = condition;
    condition = newCondition;
    if (note != null) {
      notes = note;
    }
    addLog(
      'Perubahan kondisi: ${prevCondition.label} -> ${newCondition.label}'
      '${note != null ? " | Catatan: $note" : ""}',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dailyRate': dailyRate,
        'condition': condition.name,
        'notes': notes,
      };

  /// Format JSON sesuai kolom tabel Supabase (`daily_rate`)
  Map<String, dynamic> toSupabaseJson() => {
        'id': id,
        'name': name,
        'daily_rate': dailyRate,
        'condition': condition.name,
        'notes': notes,
      };

  factory Equipment.fromJson(Map<String, dynamic> json) {
    final rate = json['daily_rate'] ?? json['dailyRate'];
    return Equipment(
      id: json['id'] as String,
      name: json['name'] as String,
      dailyRate: (rate as num).toDouble(),
      condition: EquipmentCondition.values.byName(
        (json['condition'] as String?) ?? 'good',
      ),
      notes: json['notes'] as String?,
    );
  }

  @override
  String toString() => '$name (ID: $id, Kondisi: ${condition.label})';
}
