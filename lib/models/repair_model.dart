class Repair {
  final int? id;
  final int deviceId;
  final String reportDate;
  final String problem;
  final String? repairPerson;
  final double? cost;
  final String? finishDate;
  final String status;

  // Join fields
  final String? deviceName;
  final String? deviceCode;

  Repair({
    this.id,
    required this.deviceId,
    required this.reportDate,
    required this.problem,
    this.repairPerson,
    this.cost,
    this.finishDate,
    required this.status,
    this.deviceName,
    this.deviceCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device_id': deviceId,
      'report_date': reportDate,
      'problem': problem,
      'repair_person': repairPerson,
      'cost': cost,
      'finish_date': finishDate,
      'status': status,
    };
  }

  factory Repair.fromMap(Map<String, dynamic> map) {
    return Repair(
      id: map['id'] as int?,
      deviceId: map['device_id'] as int,
      reportDate: map['report_date'] as String,
      problem: map['problem'] as String,
      repairPerson: map['repair_person'] as String?,
      cost: map['cost'] != null ? (map['cost'] as num).toDouble() : null,
      finishDate: map['finish_date'] as String?,
      status: map['status'] as String,
      deviceName: map['device_name'] as String?,
      deviceCode: map['device_code'] as String?,
    );
  }

  Repair copyWith({
    int? id,
    int? deviceId,
    String? reportDate,
    String? problem,
    String? repairPerson,
    double? cost,
    String? finishDate,
    String? status,
  }) {
    return Repair(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      reportDate: reportDate ?? this.reportDate,
      problem: problem ?? this.problem,
      repairPerson: repairPerson ?? this.repairPerson,
      cost: cost ?? this.cost,
      finishDate: finishDate ?? this.finishDate,
      status: status ?? this.status,
    );
  }

  static const List<String> statuses = [
    statusPending,
    statusInRepair,
    statusCompleted,
  ];

  static const String statusPending = 'Pending Repair';
  static const String statusInRepair = 'In Repair';
  static const String statusCompleted = 'Completed';
}
