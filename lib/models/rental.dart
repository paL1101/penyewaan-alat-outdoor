import 'equipment.dart';
import 'exceptions.dart';

enum RentalStatus {
  active('Aktif'),
  returned('Dikembalikan'),
  overdue('Terlambat');

  final String label;
  const RentalStatus(this.label);
}

class Rental with Trackable {
  final String id;
  final String equipmentId;
  final String equipmentName;
  final String renterName;
  final DateTime startDate;
  final DateTime dueDate;
  DateTime? returnDate;
  RentalStatus status;
  final double dailyRate;

  Rental({
    required this.id,
    required this.equipmentId,
    required this.equipmentName,
    required this.renterName,
    required this.startDate,
    required this.dueDate,
    this.returnDate,
    this.status = RentalStatus.active,
    required this.dailyRate,
  }) {
    addLog('Transaksi sewa dibuat: $renterName meminjam "$equipmentName"');
  }

  factory Rental.fromEquipment({
    required String id,
    required Equipment equipment,
    required String renterName,
    required DateTime startDate,
    required DateTime dueDate,
  }) {
    if (!equipment.isAvailable) {
      throw RentalException(
        'Alat "${equipment.name}" tidak dapat disewa karena kondisinya ${equipment.condition.label.toLowerCase()}.',
      );
    }

    return Rental(
      id: id,
      equipmentId: equipment.id,
      equipmentName: equipment.name,
      renterName: renterName,
      startDate: startDate,
      dueDate: dueDate,
      dailyRate: equipment.dailyRate,
    );
  }

  bool get isOverdue {
    if (status == RentalStatus.returned) return false;
    return DateTime.now().isAfter(dueDate);
  }

  double calculateTotalCost() {
    final end = returnDate ?? DateTime.now();
    final days = end.difference(startDate).inDays;
    final totalDays = days < 1 ? 1 : days;
    return totalDays * dailyRate;
  }

  double calculateLateFee({double feePerDay = 10000}) {
    final end = returnDate ?? DateTime.now();
    if (!end.isAfter(dueDate)) return 0;
    final lateDays = end.difference(dueDate).inDays;
    return lateDays > 0 ? lateDays * feePerDay : 0;
  }

  void processReturn({DateTime? actualReturnDate}) {
    if (status == RentalStatus.returned) {
      throw RentalException('Rental "$id" sudah diselesaikan sebelumnya.');
    }

    final date = actualReturnDate ?? DateTime.now();
    returnDate = date;
    final late = date.isAfter(dueDate);
    status = late ? RentalStatus.overdue : RentalStatus.returned;

    final lateDays = date.difference(dueDate).inDays;
    addLog(
      'Alat dikembalikan. Status: ${status.label}'
      '${late && lateDays > 0 ? " (Telat $lateDays hari)" : ""}',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'equipmentId': equipmentId,
        'equipmentName': equipmentName,
        'renterName': renterName,
        'startDate': startDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'returnDate': returnDate?.toIso8601String(),
        'status': status.name,
        'dailyRate': dailyRate,
      };

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      id: json['id'] as String,
      equipmentId: json['equipmentId'] as String,
      equipmentName: json['equipmentName'] as String,
      renterName: json['renterName'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      returnDate: json['returnDate'] == null
          ? null
          : DateTime.parse(json['returnDate'] as String),
      status: RentalStatus.values.byName(json['status'] as String),
      dailyRate: (json['dailyRate'] as num).toDouble(),
    );
  }

  @override
  String toString() =>
      'Rental #$id ($renterName menyewa $equipmentName) - Status: ${status.label}';
}
