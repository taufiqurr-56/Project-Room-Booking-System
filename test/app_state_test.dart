import 'package:flutter_test/flutter_test.dart';
import 'package:room_booking_project/app_state.dart';
import 'package:room_booking_project/database/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppState state;
  final tomorrow = DateTime.now().add(const Duration(days: 1));

  // Unit test berjalan di komputer, jadi pakai sqflite versi FFI.
  // (Butuh library SQLite di komputer: Windows/macOS biasanya sudah ada,
  //  Linux: sudo apt install libsqlite3-dev)
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    DatabaseHelper.customPath = inMemoryDatabasePath; // database di memori
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseHelper.instance.close(); // database baru & kosong tiap test
    state = AppState();
    await state.load();
  });

  tearDownAll(() async => DatabaseHelper.instance.close());

  Future<void> registerUser(String email, {String studentId = ''}) async {
    final err = await state.register(
      name: 'Tester',
      email: email,
      studentId: studentId,
      password: '123456',
      confirmPassword: '123456',
    );
    expect(err, isNull);
  }

  test('database berisi tepat 12 ruangan R01-R12', () async {
    expect(state.rooms.length, 12);
    expect(state.rooms.first.id, 'R01');
    expect(state.rooms.last.id, 'R12');
    expect(await DatabaseHelper.instance.getRoomById('R99'), isNull);
  });

  test('register validates input and logs the user in', () async {
    expect(
      await state.register(
        name: 'Budi',
        email: 'not-an-email',
        studentId: '',
        password: '123456',
        confirmPassword: '123456',
      ),
      isNotNull,
    );
    expect(
      await state.register(
        name: 'Budi',
        email: 'budi@student.bakrie.ac.id',
        studentId: '1222001',
        password: '123456',
        confirmPassword: '654321',
      ),
      'Passwords do not match.',
    );
    expect(
      await state.register(
        name: 'Budi',
        email: 'budi@student.bakrie.ac.id',
        studentId: '1222001',
        password: '123456',
        confirmPassword: '123456',
      ),
      isNull,
    );
    expect(state.currentUser?.name, 'Budi');
    expect(state.currentUser?.id, isNotNull);

    // Email dan student ID yang sama tidak boleh dipakai dua kali.
    expect(
      await state.register(
        name: 'Lain',
        email: 'BUDI@student.bakrie.ac.id',
        studentId: '',
        password: '123456',
        confirmPassword: '123456',
      ),
      'An account with this email already exists.',
    );
    expect(
      await state.register(
        name: 'Lain',
        email: 'lain@bakrie.ac.id',
        studentId: '1222001',
        password: '123456',
        confirmPassword: '123456',
      ),
      'This student ID is already registered.',
    );
  });

  test('login works with email or student ID', () async {
    await registerUser('sari@bakrie.ac.id', studentId: '777');
    await state.logout();
    expect(await state.login('sari@bakrie.ac.id', 'wrong'), 'Wrong password.');
    expect(await state.login('777', '123456'), isNull);
    expect(state.currentUser?.email, 'sari@bakrie.ac.id');
  });

  test('update profile and reset password', () async {
    await registerUser('a@bakrie.ac.id', studentId: '111');
    await state.logout();
    await registerUser('b@bakrie.ac.id');

    // student ID milik akun lain ditolak
    expect(
      await state.updateProfile(name: 'B', studentId: '111'),
      contains('already used'),
    );
    expect(await state.updateProfile(name: 'Bobby', studentId: '222'), isNull);
    expect(state.currentUser?.name, 'Bobby');

    expect(
      await state.resetPassword('b@bakrie.ac.id', 'newpass1', 'newpass1'),
      isNull,
    );
    await state.logout();
    expect(await state.login('222', 'newpass1'), isNull);
  });

  test('double booking the same room and hour is rejected', () async {
    await registerUser('andi@bakrie.ac.id');
    expect(
      await state.book(
        roomId: 'R01',
        date: tomorrow,
        startHour: 9,
        endHour: 11,
        purpose: 'Study group',
        attendees: 10,
      ),
      isNull,
    );

    expect(
      await state.book(
        roomId: 'R01',
        date: tomorrow,
        startHour: 10,
        endHour: 12,
        purpose: 'Meeting',
        attendees: 5,
      ),
      contains('already booked'),
    );

    // Back-to-back is fine.
    expect(
      await state.book(
        roomId: 'R01',
        date: tomorrow,
        startHour: 11,
        endHour: 12,
        purpose: 'Meeting',
        attendees: 5,
      ),
      isNull,
    );

    // Terlalu banyak peserta (R09 kapasitas 12).
    expect(
      await state.book(
        roomId: 'R09',
        date: tomorrow,
        startHour: 9,
        endHour: 10,
        purpose: 'Big class',
        attendees: 50,
      ),
      contains('only fits'),
    );
  });

  test('booking rules: unknown room, hours, empty purpose', () async {
    await registerUser('rule@bakrie.ac.id');
    Future<String?> tryBook({
      String room = 'R01',
      int start = 9,
      int end = 10,
      String purpose = 'Kelas',
      DateTime? date,
    }) => state.book(
      roomId: room,
      date: date ?? tomorrow,
      startHour: start,
      endHour: end,
      purpose: purpose,
      attendees: 5,
    );

    expect(await tryBook(room: 'A101'), contains('does not exist'));
    expect(await tryBook(room: 'R13'), contains('does not exist'));
    expect(await tryBook(start: 6), contains('between'));
    expect(await tryBook(end: 22), contains('between'));
    expect(await tryBook(start: 10, end: 10), contains('after start'));
    expect(await tryBook(purpose: '  '), contains('purpose'));
    expect(
      await tryBook(date: DateTime.now().subtract(const Duration(days: 2))),
      contains('past'),
    );
    expect(
      await tryBook(date: DateTime.now().add(const Duration(days: 40))),
      contains('30 days'),
    );
  });

  test('cancelled booking frees the slot', () async {
    await registerUser('rina@bakrie.ac.id');
    await state.book(
      roomId: 'R03',
      date: tomorrow,
      startHour: 13,
      endHour: 15,
      purpose: 'Seminar',
      attendees: 40,
    );
    expect(state.myUpcoming.length, 1);
    expect(await state.cancelBooking(state.myUpcoming.first.id!), isNull);
    expect(state.myUpcoming, isEmpty);
    expect(state.myHistory.length, 1);
    expect(state.conflictFor('R03', tomorrow, 13, 15), isNull);
    expect(
      await DatabaseHelper.instance.findConflict('R03', tomorrow, 13, 15),
      isNull,
    );
  });

  test('user cannot cancel or delete another user\'s booking', () async {
    await registerUser('owner@bakrie.ac.id');
    await state.book(
      roomId: 'R02',
      date: tomorrow,
      startHour: 8,
      endHour: 9,
      purpose: 'Punya owner',
      attendees: 3,
    );
    final bookingId = state.myUpcoming.first.id!;
    await state.logout();

    await registerUser('other@bakrie.ac.id');
    expect(await state.cancelBooking(bookingId), contains('own'));
    expect(await state.deleteBooking(bookingId), contains('own'));
    expect(
      (await DatabaseHelper.instance.getBookingsByRoomAndDate('R02', tomorrow))
          .length,
      1,
    );
  });

  test('update booking and delete from history', () async {
    await registerUser('edit@bakrie.ac.id');
    await state.book(
      roomId: 'R04',
      date: tomorrow,
      startHour: 8,
      endHour: 9,
      purpose: 'Awal',
      attendees: 5,
    );
    final id = state.myUpcoming.first.id!;
    expect(
      await state.updateBooking(
        id,
        startHour: 9,
        endHour: 11,
        purpose: 'Diubah',
      ),
      isNull,
    );
    expect(state.myUpcoming.first.purpose, 'Diubah');
    expect(state.myUpcoming.first.startHour, 9);

    // Booking aktif yang belum lewat tidak bisa langsung dihapus.
    expect(await state.deleteBooking(id), contains('Cancel the booking first'));
    await state.cancelBooking(id);
    expect(await state.deleteBooking(id), isNull);
    expect(state.myBookings, isEmpty);
  });

  test('deleting an account also deletes its bookings (cascade)', () async {
    await registerUser('gone@bakrie.ac.id');
    await state.book(
      roomId: 'R05',
      date: tomorrow,
      startHour: 8,
      endHour: 10,
      purpose: 'Akan hilang',
      attendees: 5,
    );
    expect(state.allBookings.length, 1);
    expect(await state.deleteAccount(), isNull);
    expect(state.currentUser, isNull);
    expect(state.allBookings, isEmpty);
    expect(
      await DatabaseHelper.instance.getUserByEmail('gone@bakrie.ac.id'),
      isNull,
    );
  });
}
