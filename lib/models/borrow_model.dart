class Borrow {
  final int? id;
  final int deviceId;
  final String teacherName;
  final int quantity;
  final String borrowDate;
  final String? returnDate;
  final String status;

  // Join fields
  final String? deviceName;
  final String? deviceCode;

  Borrow({
    this.id,
    required this.deviceId,
    required this.teacherName,
    required this.quantity,
    required this.borrowDate,
    this.returnDate,
    required this.status,
    this.deviceName,
    this.deviceCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'device_id': deviceId,
      'teacher_name': teacherName,
      'quantity': quantity,
      'borrow_date': borrowDate,
      'return_date': returnDate,
      'status': status,
    };
  }

  factory Borrow.fromMap(Map<String, dynamic> map) {
    return Borrow(
      id: map['id'] as int?,
      deviceId: map['device_id'] as int,
      teacherName: map['teacher_name'] as String,
      quantity: map['quantity'] as int,
      borrowDate: map['borrow_date'] as String,
      returnDate: map['return_date'] as String?,
      status: map['status'] as String,
      deviceName: map['device_name'] as String?,
      deviceCode: map['device_code'] as String?,
    );
  }

  Borrow copyWith({
    int? id,
    int? deviceId,
    String? teacherName,
    int? quantity,
    String? borrowDate,
    String? returnDate,
    String? status,
  }) {
    return Borrow(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      teacherName: teacherName ?? this.teacherName,
      quantity: quantity ?? this.quantity,
      borrowDate: borrowDate ?? this.borrowDate,
      returnDate: returnDate ?? this.returnDate,
      status: status ?? this.status,
    );
  }

  static const List<String> statuses = [
    statusBorrowed,
    statusReturned,
    statusOverdue,
  ];

  static const String statusBorrowed = 'Borrowed';
  static const String statusReturned = 'Returned';
  static const String statusOverdue = 'Overdue';
}
