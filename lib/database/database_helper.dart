import 'package:flutter/foundation.dart'; // untuk debugPrint
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models.dart';

/// Satu-satunya tempat yang berbicara langsung dengan SQLite.
///
/// Aturan ruangan:
/// - Tabel `rooms` diisi sekali (seed) di onCreate dengan R01–R12.
/// - Untuk `rooms` hanya ada fungsi BACA: getAllRooms() dan getRoomById().
///   Tidak ada insert / update / delete ruangan yang bisa dipanggil dari UI.
class DatabaseHelper {
  DatabaseHelper._();

  /// Satu instance untuk seluruh aplikasi (singleton).
  static final DatabaseHelper instance = DatabaseHelper._();

  /// Diisi hanya oleh unit test (mis. inMemoryDatabasePath).
  /// Kalau null, dipakai file 'room_booking.db' di folder database aplikasi.
  static String? customPath;

  Future<Database>? _dbFuture;

  Future<Database> get database => _dbFuture ??= _open();

  Future<Database> _open() async {
    final path =
        customPath ?? p.join(await getDatabasesPath(), 'room_booking.db');
    return openDatabase(
      path,
      version: 1,
      // PRAGMA foreign_keys harus dijalankan setiap kali database dibuka.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  /// Dipanggil sekali saja, saat file database belum ada.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT NOT NULL,
        email      TEXT NOT NULL UNIQUE,
        student_id TEXT UNIQUE,
        password   TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE rooms (
        id         TEXT PRIMARY KEY,
        name       TEXT NOT NULL,
        building   TEXT NOT NULL,
        floor      INTEGER NOT NULL,
        capacity   INTEGER NOT NULL,
        facilities TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        room_id    TEXT NOT NULL,
        user_id    INTEGER NOT NULL,
        date       TEXT NOT NULL,
        start_hour INTEGER NOT NULL,
        end_hour   INTEGER NOT NULL,
        purpose    TEXT NOT NULL,
        attendees  INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        cancelled  INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (room_id) REFERENCES rooms (id),
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Seed 12 ruangan (R01–R12), hanya terjadi di sini.
    final batch = db.batch();
    for (final room in seedRooms) {
      batch.insert('rooms', room.toMap());
    }
    await batch.commit(noResult: true);
  }

  /// Menutup database (dipakai di unit test).
  Future<void> close() async {
    final future = _dbFuture;
    _dbFuture = null;
    if (future != null) await (await future).close();
  }

  // ================================================================ DEBUG

  /// DEBUG: cetak isi semua tabel ke terminal.
  /// Panggil setelah insert / update / delete untuk melihat hasilnya.
  Future<void> debugDump() async {
    final db = await database;
    for (final t in ['users', 'rooms', 'bookings']) {
      final rows = await db.query(t);
      debugPrint('== $t (${rows.length}) ==');
      for (final r in rows) {
        debugPrint(r.toString());
      }
    }
  }

  // ================================================================ ROOMS
  // READ ONLY.

  Future<List<Room>> getAllRooms() async {
    final db = await database;
    final rows = await db.query('rooms', orderBy: 'id');
    return rows.map(Room.fromMap).toList();
  }

  Future<Room?> getRoomById(String id) async {
    final db = await database;
    final rows = await db.query('rooms', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Room.fromMap(rows.first);
  }

  // ================================================================ USERS

  /// CREATE: simpan user baru, mengembalikan id barunya.
  Future<int> insertUser(AppUser user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  /// READ: cari user dari id (dipakai untuk session login).
  Future<AppUser?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// READ: cari user dari email ATAU student_id (tidak peka huruf besar/kecil).
  Future<AppUser?> getUserByEmailOrStudentId(String key) async {
    final db = await database;
    final k = key.trim().toLowerCase();
    final rows = await db.query(
      'users',
      where: 'lower(email) = ? OR lower(student_id) = ?',
      whereArgs: [k, k],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'lower(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<AppUser?> getUserByStudentId(String studentId) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'lower(student_id) = ?',
      whereArgs: [studentId.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// UPDATE: ubah nama dan student_id.
  Future<void> updateUserProfile(int id, String name, String studentId) async {
    final db = await database;
    await db.update(
      'users',
      {'name': name, 'student_id': studentId.isEmpty ? null : studentId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// UPDATE: ganti password.
  Future<void> updateUserPassword(int id, String password) async {
    final db = await database;
    await db.update(
      'users',
      {'password': password},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// DELETE: hapus akun. Booking milik user ikut terhapus
  /// karena FOREIGN KEY ... ON DELETE CASCADE.
  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // ============================================================== BOOKINGS

  /// CREATE: simpan booking baru, mengembalikan id barunya.
  /// (room_id harus ada di tabel rooms, kalau tidak foreign key menolaknya.)
  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return db.insert('bookings', booking.toMap());
  }

  /// READ: semua booking (aktif maupun dibatalkan).
  Future<List<Booking>> getAllBookings() async {
    final db = await database;
    final rows = await db.query('bookings', orderBy: 'date, start_hour');
    return rows.map(Booking.fromMap).toList();
  }

  /// READ: semua booking milik satu user (upcoming + history).
  Future<List<Booking>> getBookingsByUser(int userId) async {
    final db = await database;
    final rows = await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date, start_hour',
    );
    return rows.map(Booking.fromMap).toList();
  }

  /// READ: booking AKTIF sebuah ruangan pada tanggal tertentu.
  Future<List<Booking>> getBookingsByRoomAndDate(
    String roomId,
    DateTime date,
  ) async {
    final db = await database;
    final rows = await db.query(
      'bookings',
      where: 'room_id = ? AND date = ? AND cancelled = 0',
      whereArgs: [roomId, dateKey(date)],
      orderBy: 'start_hour',
    );
    return rows.map(Booking.fromMap).toList();
  }

  /// READ: cek bentrok jam lewat SQL.
  /// Dua jam bentrok kalau: mulai_lama < selesai_baru DAN mulai_baru < selesai_lama.
  /// [ignoreBookingId] dipakai saat mengubah booking (agar tidak bentrok
  /// dengan dirinya sendiri).
  Future<Booking?> findConflict(
    String roomId,
    DateTime date,
    int startHour,
    int endHour, {
    int? ignoreBookingId,
  }) async {
    final db = await database;
    final rows = await db.query(
      'bookings',
      where:
          'room_id = ? AND date = ? AND cancelled = 0 '
          'AND start_hour < ? AND end_hour > ? AND id != ?',
      whereArgs: [
        roomId,
        dateKey(date),
        endHour,
        startHour,
        ignoreBookingId ?? -1,
      ],
      limit: 1,
    );
    return rows.isEmpty ? null : Booking.fromMap(rows.first);
  }

  /// UPDATE: batalkan booking (cancelled = 1).
  /// Syarat `user_id = ?` memastikan hanya pemilik yang bisa membatalkan.
  /// Mengembalikan jumlah baris yang berubah (0 = bukan miliknya / tidak ada).
  Future<int> cancelBooking(int bookingId, int userId) async {
    final db = await database;
    return db.update(
      'bookings',
      {'cancelled': 1},
      where: 'id = ? AND user_id = ?',
      whereArgs: [bookingId, userId],
    );
  }

  /// UPDATE (opsional): ubah jam dan tujuan booking milik sendiri.
  Future<int> updateBooking(
    int bookingId,
    int userId, {
    required int startHour,
    required int endHour,
    required String purpose,
  }) async {
    final db = await database;
    return db.update(
      'bookings',
      {'start_hour': startHour, 'end_hour': endHour, 'purpose': purpose},
      where: 'id = ? AND user_id = ?',
      whereArgs: [bookingId, userId],
    );
  }

  /// DELETE: hapus booking milik sendiri.
  Future<int> deleteBooking(int bookingId, int userId) async {
    final db = await database;
    return db.delete(
      'bookings',
      where: 'id = ? AND user_id = ?',
      whereArgs: [bookingId, userId],
    );
  }
}
