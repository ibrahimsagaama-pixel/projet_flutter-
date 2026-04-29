import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/booking.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'padel_booking.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        token TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        court_id TEXT NOT NULL,
        court_name TEXT NOT NULL,
        date TEXT NOT NULL,
        time_slot TEXT NOT NULL,
        total_price REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'confirmed',
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  // ─── USER CRUD ───────────────────────────────────────────────────────────────

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<void> updateUserToken(int userId, String token) async {
    final db = await database;
    await db.update(
      'users',
      {'token': token},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<void> clearUserToken(int userId) async {
    final db = await database;
    await db.update(
      'users',
      {'token': null},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<User?> getUserByToken(String token) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'token = ?',
      whereArgs: [token],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  /// Debug uniquement — affiche tous les users dans la console
  Future<void> debugPrintAllUsers() async {
    final db = await database;
    final maps = await db.query('users');
    print('=== TOUS LES USERS EN BASE (${maps.length}) ===');
    for (final m in maps) {
      print('  id=${m['id']}, email="${m['email']}", hash="${m['password_hash']}"');
    }
    print('==========================================');
  }

  // ─── BOOKING CRUD ────────────────────────────────────────────────────────────

  Future<List<Booking>> getBookingsByUser(int userId) async {
    final db = await database;
    final maps = await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return maps.map((m) => Booking.fromMap(m)).toList();
  }

  Future<Booking?> getBookingById(int id) async {
    final db = await database;
    final maps = await db.query(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Booking.fromMap(maps.first);
  }

  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return await db.insert('bookings', booking.toMap());
  }

  Future<void> updateBooking(Booking booking) async {
    final db = await database;
    await db.update(
      'bookings',
      booking.toMap(),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  Future<void> deleteBooking(int id) async {
    final db = await database;
    await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> hasConflict(int userId, String courtId, DateTime date, String timeSlot) async {
    final db = await database;
    final maps = await db.query(
      'bookings',
      where: 'court_id = ? AND date = ? AND time_slot = ? AND status != ?',
      whereArgs: [courtId, date.toIso8601String(), timeSlot, 'cancelled'],
    );
    return maps.isNotEmpty;
  }

  /// Retourne tous les créneaux déjà réservés pour un terrain/date (tous utilisateurs)
  Future<Set<String>> getBookedSlots(String courtId, DateTime date) async {
    final db = await database;
    // Normaliser la date sans l'heure pour la comparaison
    final dateStr = DateTime(date.year, date.month, date.day).toIso8601String();
    final maps = await db.query(
      'bookings',
      columns: ['time_slot'],
      where: "court_id = ? AND date LIKE ? AND status != ?",
      whereArgs: [courtId, '${dateStr.substring(0, 10)}%', 'cancelled'],
    );
    return maps.map((m) => m['time_slot'] as String).toSet();
  }
}
