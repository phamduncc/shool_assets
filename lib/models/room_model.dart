class Room {
  final int? id;
  final String roomName;
  final String roomCode;
  final String? manager;
  final String? location;

  Room({
    this.id,
    required this.roomName,
    required this.roomCode,
    this.manager,
    this.location,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'room_name': roomName,
      'room_code': roomCode,
      'manager': manager,
      'location': location,
    };
  }

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] as int?,
      roomName: map['room_name'] as String,
      roomCode: map['room_code'] as String,
      manager: map['manager'] as String?,
      location: map['location'] as String?,
    );
  }

  Room copyWith({
    int? id,
    String? roomName,
    String? roomCode,
    String? manager,
    String? location,
  }) {
    return Room(
      id: id ?? this.id,
      roomName: roomName ?? this.roomName,
      roomCode: roomCode ?? this.roomCode,
      manager: manager ?? this.manager,
      location: location ?? this.location,
    );
  }
}
