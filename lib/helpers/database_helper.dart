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
      version: 1,
      onCreate: _createDB,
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
        status TEXT NOT NULL DEFAULT 'Hoạt động tốt',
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
        status TEXT NOT NULL DEFAULT 'Đang mượn',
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
        status TEXT NOT NULL DEFAULT 'Chờ sửa',
        FOREIGN KEY (device_id) REFERENCES devices (id) ON DELETE CASCADE
      )
    ''');

    // Insert sample rooms
    await db.insert('rooms', {'room_name': 'Phòng học 101', 'room_code': 'PH101', 'manager': 'Nguyễn Văn A', 'location': 'Tầng 1, Dãy A'});
    await db.insert('rooms', {'room_name': 'Phòng học 102', 'room_code': 'PH102', 'manager': 'Trần Thị B', 'location': 'Tầng 1, Dãy A'});
    await db.insert('rooms', {'room_name': 'Phòng thí nghiệm Lý', 'room_code': 'PTN-LY', 'manager': 'Lê Văn C', 'location': 'Tầng 2, Dãy B'});
    await db.insert('rooms', {'room_name': 'Phòng thí nghiệm Hóa', 'room_code': 'PTN-HOA', 'manager': 'Phạm Thị D', 'location': 'Tầng 2, Dãy B'});
    await db.insert('rooms', {'room_name': 'Phòng Tin học', 'room_code': 'PTH01', 'manager': 'Hoàng Văn E', 'location': 'Tầng 3, Dãy A'});
    await db.insert('rooms', {'room_name': 'Thư viện', 'room_code': 'TV01', 'manager': 'Vũ Thị F', 'location': 'Tầng 1, Dãy C'});
    await db.insert('rooms', {'room_name': 'Phòng thiết bị', 'room_code': 'PTB01', 'manager': 'Đỗ Văn G', 'location': 'Tầng 1, Dãy C'});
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
    final result = await db.query('devices', where: 'room_id = ?', whereArgs: [roomId], orderBy: 'name ASC');
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> getDevicesByCategory(String category) async {
    final db = await database;
    final result = await db.query('devices', where: 'category = ?', whereArgs: [category], orderBy: 'name ASC');
    return result.map((map) => Device.fromMap(map)).toList();
  }

  Future<List<Device>> getDevicesByStatus(String status) async {
    final db = await database;
    final result = await db.query('devices', where: 'status = ?', whereArgs: [status], orderBy: 'name ASC');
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
    final result = await db.rawQuery('''
      SELECT b.*, d.name as device_name, d.code as device_code
      FROM borrows b
      LEFT JOIN devices d ON b.device_id = d.id
      WHERE b.status = 'Đang mượn'
      ORDER BY b.borrow_date DESC
    ''');
    return result.map((map) => Borrow.fromMap(map)).toList();
  }

  Future<List<Borrow>> getBorrowHistory() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT b.*, d.name as device_name, d.code as device_code
      FROM borrows b
      LEFT JOIN devices d ON b.device_id = d.id
      WHERE b.status != 'Đang mượn'
      ORDER BY b.return_date DESC
    ''');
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
    final result = await db.rawQuery('''
      SELECT r.*, d.name as device_name, d.code as device_code
      FROM repairs r
      LEFT JOIN devices d ON r.device_id = d.id
      WHERE r.status != 'Đã sửa xong'
      ORDER BY r.report_date DESC
    ''');
    return result.map((map) => Repair.fromMap(map)).toList();
  }

  // ==================== STATISTICS ====================

  Future<Map<String, int>> getDeviceStats() async {
    final db = await database;

    final total = await db.rawQuery('SELECT COALESCE(SUM(quantity), 0) as total FROM devices');
    final active = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = 'Hoạt động tốt'");
    final inUse = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = 'Đang sử dụng'");
    final broken = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = 'Hỏng'");
    final repairing = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = 'Đang sửa chữa'");
    final disposed = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM devices WHERE status = 'Thanh lý'");
    final borrowing = await db.rawQuery("SELECT COALESCE(SUM(quantity), 0) as total FROM borrows WHERE status = 'Đang mượn'");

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
