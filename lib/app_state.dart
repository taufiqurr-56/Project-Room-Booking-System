import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database/database_helper.dart';
import 'models.dart';

/// Menyimpan state aplikasi. Data user, ruangan, dan booking ada di SQLite
/// (lewat DatabaseHelper). shared_preferences hanya dipakai untuk menyimpan
/// id user yang sedang login (session).
class AppState extends ChangeNotifier {
  /// Ruangan bisa dipesan antara jam ini (07:00 – 21:00).
  static const int openHour = 7;
  static const int closeHour = 21;

  /// Maksimal berapa hari ke depan booking boleh dibuat.
  static const int maxDaysAhead = 30;

  static const _sessionKey = 'session_user_id';

  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Cache di memori supaya UI (yang sinkron) tetap bisa membaca data
  /// langsung. Cache ini diisi dari SQLite dan di-refresh setiap kali
  /// ada perubahan data.
  List<Room> rooms = [];
  List<Booking> _bookings = [];

  AppUser? currentUser;

  List<Booking> get allBookings => List.unmodifiable(_bookings);

  // ---------------------------------------------------------------- storage

  /// Dipanggil sekali di main() sebelum runApp.
  Future<void> load() async {
    rooms = await _db.getAllRooms();
    _bookings = await _db.getAllBookings();

    final prefs = await SharedPreferences.getInstance();
    final sessionId = prefs.getInt(_sessionKey);
    currentUser = sessionId == null ? null : await _db.getUserById(sessionId);
    notifyListeners();
  }

  /// Baca ulang semua booking dari database ke cache.
  Future<void> _refreshBookings() async {
    _bookings = await _db.getAllBookings();
    notifyListeners();
  }

  /// Simpan / hapus id user yang login di shared_preferences.
  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    final user = currentUser;
    if (user?.id != null) {
      await prefs.setInt(_sessionKey, user!.id!);
    } else {
      await prefs.remove(_sessionKey);
    }
  }

  // ------------------------------------------------------------------- auth

  static bool isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());

  /// Mengembalikan pesan error, atau null kalau registrasi berhasil.
  Future<String?> register({
    required String name,
    required String email,
    required String studentId,
    required String password,
    required String confirmPassword,
  }) async {
    if (name.trim().isEmpty) return 'Please enter your full name.';
    if (!isValidEmail(email)) return 'Please enter a valid email address.';
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (password != confirmPassword) return 'Passwords do not match.';
    if (await _db.getUserByEmail(email) != null) {
      return 'An account with this email already exists.';
    }
    if (studentId.trim().isNotEmpty &&
        await _db.getUserByStudentId(studentId) != null) {
      return 'This student ID is already registered.';
    }

    final newUser = AppUser(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      studentId: studentId.trim(),
      password: password,
    );
    final id = await _db.insertUser(newUser);
    await _db.debugDump(); // DEBUG: lihat user baru di terminal
    currentUser = await _db.getUserById(id);
    await _saveSession();
    notifyListeners();
    return null;
  }

  /// Login dengan email atau student ID. Mengembalikan pesan error atau null.
  Future<String?> login(String emailOrId, String password) async {
    if (emailOrId.trim().isEmpty || password.isEmpty) {
      return 'Please fill in your email and password.';
    }
    final user = await _db.getUserByEmailOrStudentId(emailOrId);
    if (user == null) return 'Account not found. Please register first.';
    if (user.password != password) return 'Wrong password.';
    currentUser = user;
    await _saveSession();
    notifyListeners();
    return null;
  }

  Future<String?> resetPassword(
    String email,
    String newPassword,
    String confirm,
  ) async {
    final user = await _db.getUserByEmailOrStudentId(email);
    if (user == null) return 'No account found with that email.';
    if (newPassword.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (newPassword != confirm) return 'Passwords do not match.';
    await _db.updateUserPassword(user.id!, newPassword);
    await _db.debugDump(); // DEBUG
    if (currentUser?.id == user.id) {
      currentUser = user.copyWith(password: newPassword);
    }
    notifyListeners();
    return null;
  }

  Future<String?> updateProfile({
    required String name,
    required String studentId,
  }) async {
    final user = currentUser;
    if (user == null) return 'You are not logged in.';
    if (name.trim().isEmpty) return 'Name cannot be empty.';
    if (studentId.trim().isNotEmpty) {
      final other = await _db.getUserByStudentId(studentId);
      if (other != null && other.id != user.id) {
        return 'This student ID is already used by another account.';
      }
    }
    await _db.updateUserProfile(user.id!, name.trim(), studentId.trim());
    await _db.debugDump(); // DEBUG
    currentUser = user.copyWith(name: name.trim(), studentId: studentId.trim());
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    currentUser = null; // langsung null supaya UI ikut berubah
    notifyListeners();
    await _saveSession();
  }

  /// Hapus akun yang sedang login. Booking milik user ikut terhapus
  /// (ON DELETE CASCADE di database).
  Future<String?> deleteAccount() async {
    final user = currentUser;
    if (user == null) return 'You are not logged in.';
    await _db.deleteUser(user.id!);
    await _db.debugDump(); // DEBUG: cek user & booking-nya hilang
    currentUser = null;
    await _saveSession();
    await _refreshBookings(); // booking user tadi sudah hilang
    return null;
  }

  // ---------------------------------------------------------------- rooms
  // Ruangan hanya dibaca. Tidak ada fungsi tambah/ubah/hapus ruangan.

  Room roomById(String id) =>
      rooms.firstWhere((r) => r.id == id, orElse: () => rooms.first);

  /// Booking aktif (tidak dibatalkan) sebuah ruangan pada tanggal tertentu.
  /// Membaca dari cache (yang selalu sama dengan isi database).
  List<Booking> bookingsFor(String roomId, DateTime date) {
    final list = _bookings
        .where((b) => b.roomId == roomId && !b.cancelled && b.isSameDay(date))
        .toList();
    list.sort((a, b) => a.startHour.compareTo(b.startHour));
    return list;
  }

  /// Versi sinkron (dari cache) untuk tampilan UI, mis. peringatan bentrok
  /// langsung di form. Pengecekan resmi saat menyimpan memakai SQL
  /// (DatabaseHelper.findConflict).
  Booking? conflictFor(String roomId, DateTime date, int start, int end) {
    for (final b in _bookings) {
      if (b.roomId == roomId && !b.cancelled && b.overlaps(date, start, end)) {
        return b;
      }
    }
    return null;
  }

  bool isFreeNow(String roomId) {
    final now = DateTime.now();
    if (now.hour < openHour || now.hour >= closeHour) return false;
    return conflictFor(roomId, now, now.hour, now.hour + 1) == null;
  }

  int get roomsFreeNow => rooms.where((r) => isFreeNow(r.id)).length;

  // -------------------------------------------------------------- bookings

  /// Cek semua aturan booking. Mengembalikan pesan error atau null.
  /// [ignoreBookingId] dipakai saat mengubah booking.
  Future<String?> _checkBookingRules({
    required Room room,
    required DateTime date,
    required int startHour,
    required int endHour,
    required String purpose,
    required int attendees,
    int? ignoreBookingId,
  }) async {
    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    if (purpose.trim().isEmpty) return 'Please describe the purpose.';
    if (attendees < 1) return 'Number of attendees must be at least 1.';
    if (attendees > room.capacity) {
      return '${room.name} only fits ${room.capacity} people.';
    }
    if (startHour < openHour || endHour > closeHour) {
      return 'Rooms can only be booked between '
          '${_hh(openHour)} and ${_hh(closeHour)}.';
    }
    if (endHour <= startHour) return 'End time must be after start time.';
    if (day.isBefore(todayDate)) return 'You cannot book a date in the past.';
    if (day.difference(todayDate).inDays > maxDaysAhead) {
      return 'You can only book up to $maxDaysAhead days ahead.';
    }
    if (day == todayDate && startHour < today.hour) {
      return 'That time has already passed.';
    }
    // Cek bentrok jam lewat query SQL.
    final conflict = await _db.findConflict(
      room.id,
      day,
      startHour,
      endHour,
      ignoreBookingId: ignoreBookingId,
    );
    if (conflict != null) {
      return '${room.name} is already booked '
          '${_hh(conflict.startHour)}–${_hh(conflict.endHour)} '
          'for "${conflict.purpose}".';
    }
    return null;
  }

  /// Membuat booking. Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> book({
    required String roomId,
    required DateTime date,
    required int startHour,
    required int endHour,
    required String purpose,
    required int attendees,
  }) async {
    final user = currentUser;
    if (user == null) return 'Please log in first.';

    // room_id harus salah satu ruangan di tabel rooms (R01–R12).
    final room = await _db.getRoomById(roomId);
    if (room == null) return 'Room "$roomId" does not exist.';

    final error = await _checkBookingRules(
      room: room,
      date: date,
      startHour: startHour,
      endHour: endHour,
      purpose: purpose,
      attendees: attendees,
    );
    if (error != null) return error;

    await _db.insertBooking(
      Booking(
        roomId: roomId,
        userId: user.id!,
        date: DateTime(date.year, date.month, date.day),
        startHour: startHour,
        endHour: endHour,
        purpose: purpose.trim(),
        attendees: attendees,
        createdAt: DateTime.now(),
      ),
    );
    await _db.debugDump(); // DEBUG
    await _refreshBookings();
    return null;
  }

  /// Membatalkan booking milik sendiri. Mengembalikan pesan error atau null.
  Future<String?> cancelBooking(int id) async {
    final user = currentUser;
    if (user == null) return 'Please log in first.';
    final changed = await _db.cancelBooking(id, user.id!);
    if (changed == 0) return 'You can only cancel your own bookings.';
    await _db.debugDump(); // DEBUG: cek kolom cancelled = 1
    await _refreshBookings();
    return null;
  }

  /// (Opsional) Mengubah jam dan tujuan booking milik sendiri.
  Future<String?> updateBooking(
    int id, {
    required int startHour,
    required int endHour,
    required String purpose,
  }) async {
    final user = currentUser;
    if (user == null) return 'Please log in first.';

    final matches = _bookings.where((b) => b.id == id && b.userId == user.id);
    if (matches.isEmpty) return 'You can only edit your own bookings.';
    final booking = matches.first;
    if (booking.cancelled) return 'A cancelled booking cannot be edited.';

    final room = await _db.getRoomById(booking.roomId);
    if (room == null) return 'Room "${booking.roomId}" does not exist.';

    final error = await _checkBookingRules(
      room: room,
      date: booking.date,
      startHour: startHour,
      endHour: endHour,
      purpose: purpose,
      attendees: booking.attendees,
      ignoreBookingId: id,
    );
    if (error != null) return error;

    await _db.updateBooking(
      id,
      user.id!,
      startHour: startHour,
      endHour: endHour,
      purpose: purpose.trim(),
    );
    await _db.debugDump(); // DEBUG
    await _refreshBookings();
    return null;
  }

  /// Menghapus booking milik sendiri dari history
  /// (booking yang sudah dibatalkan atau sudah lewat).
  Future<String?> deleteBooking(int id) async {
    final user = currentUser;
    if (user == null) return 'Please log in first.';

    final matches = _bookings.where((b) => b.id == id && b.userId == user.id);
    if (matches.isEmpty) return 'You can only delete your own bookings.';
    final booking = matches.first;
    if (!booking.cancelled && !booking.isPast) {
      return 'Cancel the booking first, then delete it from history.';
    }
    await _db.deleteBooking(id, user.id!);
    await _db.debugDump(); // DEBUG
    await _refreshBookings();
    return null;
  }

  List<Booking> get myBookings {
    final id = currentUser?.id;
    return _bookings.where((b) => b.userId == id).toList();
  }

  /// Booking mendatang / sedang berjalan milik user, yang terdekat dulu.
  List<Booking> get myUpcoming {
    final list = myBookings.where((b) => !b.cancelled && !b.isPast).toList();
    list.sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  /// Booking yang sudah lewat atau dibatalkan, yang terbaru dulu.
  List<Booking> get myHistory {
    final list = myBookings.where((b) => b.cancelled || b.isPast).toList();
    list.sort((a, b) => b.start.compareTo(a.start));
    return list;
  }

  static String _hh(int h) => '${h.toString().padLeft(2, '0')}:00';
}

/// Satu instance yang dipakai semua halaman.
final AppState appState = AppState();
