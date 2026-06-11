class Device {
  final int? id;
  final String name;
  final String code;
  final String category;
  final int? roomId;
  final int quantity;
  final String? purchaseDate;
  final double? price;
  final String status;
  final String? note;

  Device({
    this.id,
    required this.name,
    required this.code,
    required this.category,
    this.roomId,
    required this.quantity,
    this.purchaseDate,
    this.price,
    required this.status,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'category': category,
      'room_id': roomId,
      'quantity': quantity,
      'purchase_date': purchaseDate,
      'price': price,
      'status': status,
      'note': note,
    };
  }

  factory Device.fromMap(Map<String, dynamic> map) {
    return Device(
      id: map['id'] as int?,
      name: map['name'] as String,
      code: map['code'] as String,
      category: map['category'] as String,
      roomId: map['room_id'] as int?,
      quantity: map['quantity'] as int,
      purchaseDate: map['purchase_date'] as String?,
      price: map['price'] != null ? (map['price'] as num).toDouble() : null,
      status: map['status'] as String,
      note: map['note'] as String?,
    );
  }

  Device copyWith({
    int? id,
    String? name,
    String? code,
    String? category,
    int? roomId,
    int? quantity,
    String? purchaseDate,
    double? price,
    String? status,
    String? note,
  }) {
    return Device(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      category: category ?? this.category,
      roomId: roomId ?? this.roomId,
      quantity: quantity ?? this.quantity,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      price: price ?? this.price,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }

  static const List<String> categories = [
    categoryClassroom,
    categoryLaboratory,
    categoryIT,
    categorySports,
    categoryOther,
  ];

  static const List<String> statuses = [
    statusAvailable,
    statusInUse,
    statusBroken,
    statusUnderRepair,
    statusDisposed,
  ];

  static const String categoryClassroom = 'Classroom Equipment';
  static const String categoryLaboratory = 'Laboratory Equipment';
  static const String categoryIT = 'IT Equipment';
  static const String categorySports = 'Sports Equipment';
  static const String categoryOther = 'Other Equipment';

  static const String statusAvailable = 'Available';
  static const String statusInUse = 'In Use';
  static const String statusBroken = 'Broken';
  static const String statusUnderRepair = 'Under Repair';
  static const String statusDisposed = 'Disposed';
}
