import 'equipment.dart';

class CameraEquipment extends Equipment {
  final int megapixels;
  final String? lensType;

  CameraEquipment({
    required super.id,
    required super.name,
    required super.dailyRate,
    super.condition,
    super.notes,
    required this.megapixels,
    this.lensType,
  });

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'type': 'camera',
        'megapixels': megapixels,
        'lensType': lensType,
      };

  factory CameraEquipment.fromJson(Map<String, dynamic> json) {
    return CameraEquipment(
      id: json['id'] as String,
      name: json['name'] as String,
      dailyRate: (json['dailyRate'] as num).toDouble(),
      condition: EquipmentCondition.values.byName(json['condition'] as String),
      notes: json['notes'] as String?,
      megapixels: json['megapixels'] as int,
      lensType: json['lensType'] as String?,
    );
  }

  @override
  String toString() {
    final lensInfo = lensType != null ? 'Lensa: $lensType' : 'Body Only';
    return '$name [$megapixels MP, $lensInfo] (ID: $id, Kondisi: ${condition.label})';
  }
}
