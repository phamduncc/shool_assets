import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/device_model.dart';
import '../models/room_model.dart';
import '../models/borrow_model.dart';
import '../models/repair_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('school_assets.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE rooms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        room_name TEXT NOT NULL,
        room_code TEXT NOT NULL UNIQUE,
        manager TEXT,
        location TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE devices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL UNIQUE,
        category TEXT NOT NULL,
        room_id INTEGER,
        quantity INTEGER NOT NULL DEFAULT 1,
        purchase_date TEXT,
        price REAL,
        status TEXT NOT NULL DEFAULT '${Device.statusAvailable}',
        note TEXT,
        FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE borrows (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_id INTEGER NOT NULL,
        teacher_name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        borrow_date TEXT NOT NULL,
        return_date TEXT,
        status TEXT NOT NULL DEFAULT '${Borrow.statusBorrowed}',
        FOREIGN KEY (device_id) REFERENCES devices (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE repairs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        device_id INTEGER NOT NULL,
        report_date TEXT NOT NULL,
        problem TEXT NOT NULL,
        repair_person TEXT,
        cost REAL,
        finish_date TEXT,
        status TEXT NOT NULL DEFAULT '${Repair.statusPending}',
        FOREIGN KEY (device_id) REFERENCES devices (id) ON DELETE CASCADE
      )
    ''');

    // Insert sample rooms
    await db.insert('rooms', {
      'room_name': 'Classroom 101',
      'room_code': 'PH101',
      'manager': 'Alex Nguyen',
      'location': '1st Floor, Block A',
    });
    await db.insert('rooms', {
      'room_name': 'Classroom 102',
      'room_code': 'PH102',
      'manager': 'Bella Tran',
      'location': '1st Floor, Block A',
    });
    await db.insert('rooms', {
      'room_name': 'Physics Lab',
      'room_code': 'PTN-LY',
      'manager': 'Chris Le',
      'location': '2nd Floor, Block B',
    });
    await db.insert('rooms', {
      'room_name': 'Chemistry Lab',
      'room_code': 'PTN-HOA',
      'manager': 'Diana Pham',
      'location': '2nd Floor, Block B',
    });
    await db.insert('rooms', {
      'room_name': 'Computer Lab',
      'room_code': 'PTH01',
      'manager': 'Eric Hoang',
      'location': '3rd Floor, Block A',
    });
    await db.insert('rooms', {
      'room_name': 'Library',
      'room_code': 'TV01',
      'manager': 'Fiona Vu',
      'location': '1st Floor, Block C',
    });
    await db.insert('rooms', {
      'room_name': 'Equipment Room',
      'room_code': 'PTB01',
      'manager': 'George Do',
      'location': '1st Floor, Block C',
    });
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _translateExistingData(db);
    }
  }

  Future<void> _translateExistingData(Database db) async {
    await _replaceValues(db, 'devices', 'status', {
      'Hoạt động tốt': Device.statusAvailable,
      'Đang sử dụng': Device.statusInUse,
      'Hỏng': Device.statusBroken,
      'Đang sửa chữa': Device.statusUnderRepair,
      'Thanh lý': Device.statusDisposed,
    });

    await _replaceValues(db, 'devices', 'category', {
      'Thiết bị phòng học': Device.categoryClassroom,
      'Thiết bị phòng thí nghiệm': Device.categoryLaboratory,
      'Thiết bị tin học': Device.categoryIT,
      'Thiết bị thể thao': Device.categorySports,
      'Thiết bị khác': Device.categoryOther,
    });

    await _replaceValues(db, 'borrows', 'status', {
      'Đang mượn': Borrow.statusBorrowed,
      'Đã trả': Borrow.statusReturned,
      'Trả trễ': Borrow.statusOverdue,
    });

    await _replaceValues(db, 'repairs', 'status', {
      'Chờ sửa': Repair.statusPending,
      'Đang sửa': Repair.statusInRepair,
      'Đã sửa xong': Repair.statusCompleted,
    });

    await _replaceValues(db, 'rooms', 'room_name', {
      'Phòng học 101': 'Classroom 101',
      'Phòng học 102': 'Classroom 102',
      'Phòng thí nghiệm Lý': 'Physics Lab',
      'Phòng thí nghiệm Hóa': 'Chemistry Lab',
      'Phòng Tin học': 'Computer Lab',
      'Thư viện': 'Library',
      'Phòng thiết bị': 'Equipment Room',
    });

    await _replaceValues(db, 'rooms', 'manager', {
      'Nguyễn Văn A': 'Alex Nguyen',
      'Trần Thị B': 'Bella Tran',
      'Lê Văn C': 'Chris Le',
      'Phạm Thị D': 'Diana Pham',
      'Hoàng Văn E': 'Eric Hoang',
      'Vũ Thị F': 'Fiona Vu',
      'Đỗ Văn G': 'George Do',
    });

    await _replaceValues(db, 'rooms', 'location', {
      'Tầng 1, Dãy A': '1st Floor, Block A',
      'Tầng 2, Dãy B': '2nd Floor, Block B',
      'Tầng 3, Dãy A': '3rd Floor, Block A',
      'Tầng 1, Dãy C': '1st Floor, Block C',
    });

    await _replaceValues(db, 'devices', 'name', {
      'Máy chiếu Epson EB-X05': 'Epson EB-X05 Projector',
      'Tivi Samsung 55"': 'Samsung 55" TV',
      'Loa Marshall Kilburn': 'Marshall Kilburn Speaker',
      'Máy tính Dell Optiplex': 'Dell Optiplex Computer',
      'Máy in HP LaserJet': 'HP LaserJet Printer',
      'Kính hiển vi Olympus': 'Olympus Microscope',
      'Bộ thí nghiệm Vật lý': 'Physics Experiment Kit',
      'Bộ thí nghiệm Hóa học': 'Chemistry Experiment Kit',
      'Quạt trần Panasonic': 'Panasonic Ceiling Fan',
      'Máy lạnh Daikin': 'Daikin Air Conditioner',
      'Bóng đá Molten': 'Molten Soccer Ball',
      'Bảng điện tử Samsung': 'Samsung Interactive Board',
    });
  }

  Future<void> _replaceValues(
    Database db,
    String table,
    String column,
    Map<String, String> values,
  ) async {
    for (final entry in values.entries) {
      await db.update(
        table,
        {column: entry.value},
        where: '$column = ?',
        whereArgs: [entry.key],
      );
    }
  }

  // ==================== DEVICE OPERATIONS ====================

  Future<int> insertDevice(Device device) async {
    final db = await database;
    return await db.insert('devices', device.toMap()..remove('id'));
  }

  Future<int> updateDevice(Device device) async {
    final db = await database;
    return await db.update(
      'devices',
      device.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [device.id],
    );
  }

  Future<int> deleteDevice(int id) async {
    final db = await database;
    return await db.delete('devices', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Device>> getAllDevices() async {
    final db = await database;
    final result = await db.query('devices', orderBy: 'name ASC');
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> getDevicesByRoom(int roomId) async {
    final db = await database;
    final result = await db.query(
      'devices',
      where: 'room_id = ?',
      whereArgs: [roomId],
      orderBy: 'name ASC',
    );
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> getDevicesByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'devices',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'name ASC',
    );
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> getDevicesByStatus(String status) async {
    final db = await database;
    final result = await db.query(
      'devices',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'name ASC',
    );
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> searchDevices(String query) async {
    final db = await database;
    final result = await db.query(
      'devices',
      where: 'name LIKE ? OR code LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<Device?> getDeviceById(int id) async {
    final db = await database;
    final result = await db.query('devices', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Device.fromMap(result.first);
  }

  // ==================== ROOM OPERATIONS ====================

  Future<int> insertRoom(Room room) async {
    final db = await database;
    return await db.insert('rooms', room.toMap()..remove('id'));
  }

  Future<int> updateRoom(Room room) async {
    final db = await database;
    return await db.update(
      'rooms',
      room.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [room.id],
    );
  }

  Future<int> deleteRoom(int id) async {
    final db = await database;
    return await db.delete('rooms', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Room>> getAllRooms() async {
    final db = await database;
    final result = await db.query('rooms', orderBy: 'room_name ASC');
    return result.map((map) => Room.fromMap(map)).toList();
  }

  Future<Room?> getRoomById(int id) async {
    final db = await database;
    final result = await db.query('rooms', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Room.fromMap(result.first);
  }

  Future<int> getDeviceCountByRoom(int roomId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE room_id = ?',
      [roomId],
    );
    return (result.first['total'] as num).toInt();
  }

  // ==================== BORROW OPERATIONS ====================

  Future<int> insertBorrow(Borrow borrow) async {
    final db = await database;
    return await db.insert('borrows', borrow.toMap()..remove('id'));
  }

  Future<int> updateBorrow(Borrow borrow) async {
    final db = await database;
    return await db.update(
      'borrows',
      borrow.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [borrow.id],
    );
  }

  Future<int> deleteBorrow(int id) async {
    final db = await database;
    return await db.delete('borrows', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Borrow>> getAllBorrows() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT b.*, d.name as device_name, d.code as device_code
      FROM borrows b
      LEFT JOIN devices d ON b.device_id = d.id
      ORDER BY b.borrow_date DESC
    ''');
    return result.map((map) => Borrow.fromMap(map)).toList();
  }

  Future<List<Borrow>> getActiveBorrows() async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT b.*, d.name as device_name, d.code as device_code
      FROM borrows b
      LEFT JOIN devices d ON b.device_id = d.id
      WHERE b.status = ?
      ORDER BY b.borrow_date DESC
    ''',
      [Borrow.statusBorrowed],
    );
    return result.map((map) => Borrow.fromMap(map)).toList();
  }

  Future<List<Borrow>> getBorrowHistory() async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT b.*, d.name as device_name, d.code as device_code
      FROM borrows b
      LEFT JOIN devices d ON b.device_id = d.id
      WHERE b.status != ?
      ORDER BY b.return_date DESC
    ''',
      [Borrow.statusBorrowed],
    );
    return result.map((map) => Borrow.fromMap(map)).toList();
  }

  // ==================== REPAIR OPERATIONS ====================

  Future<int> insertRepair(Repair repair) async {
    final db = await database;
    return await db.insert('repairs', repair.toMap()..remove('id'));
  }

  Future<int> updateRepair(Repair repair) async {
    final db = await database;
    return await db.update(
      'repairs',
      repair.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [repair.id],
    );
  }

  Future<int> deleteRepair(int id) async {
    final db = await database;
    return await db.delete('repairs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Repair>> getAllRepairs() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT r.*, d.name as device_name, d.code as device_code
      FROM repairs r
      LEFT JOIN devices d ON r.device_id = d.id
      ORDER BY r.report_date DESC
    ''');
    return result.map((map) => Repair.fromMap(map)).toList();
  }

  Future<List<Repair>> getActiveRepairs() async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT r.*, d.name as device_name, d.code as device_code
      FROM repairs r
      LEFT JOIN devices d ON r.device_id = d.id
      WHERE r.status != ?
      ORDER BY r.report_date DESC
    ''',
      [Repair.statusCompleted],
    );
    return result.map((map) => Repair.fromMap(map)).toList();
  }

  // ==================== STATISTICS ====================

  Future<Map<String, int>> getDeviceStats() async {
    final db = await database;

    final total = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices',
    );
    final active = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = ?',
      [Device.statusAvailable],
    );
    final inUse = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = ?',
      [Device.statusInUse],
    );
    final broken = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = ?',
      [Device.statusBroken],
    );
    final repairing = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = ?',
      [Device.statusUnderRepair],
    );
    final disposed = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = ?',
      [Device.statusDisposed],
    );
    final borrowing = await db.rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) as total FROM borrows WHERE status = ?',
      [Borrow.statusBorrowed],
    );

    return {
      'total': (total.first['total'] as num).toInt(),
      'active': (active.first['total'] as num).toInt(),
      'inUse': (inUse.first['total'] as num).toInt(),
      'broken': (broken.first['total'] as num).toInt(),
      'repairing': (repairing.first['total'] as num).toInt(),
      'disposed': (disposed.first['total'] as num).toInt(),
      'borrowing': (borrowing.first['total'] as num).toInt(),
    };
  }

  Future<List<Map<String, dynamic>>> getDeviceCountByCategory() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT category, COALESCE(SUM(quantity), 0) as total
      FROM devices
      GROUP BY category
      ORDER BY total DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getDeviceCountByRoomStats() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT r.room_name, COALESCE(SUM(d.quantity), 0) as total
      FROM rooms r
      LEFT JOIN devices d ON r.id = d.room_id
      GROUP BY r.id, r.room_name
      ORDER BY total DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getDeviceCountByStatus() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT status, COALESCE(SUM(quantity), 0) as total
      FROM devices
      GROUP BY status
      ORDER BY total DESC
    ''');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
