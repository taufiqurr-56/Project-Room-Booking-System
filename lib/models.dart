// Data models untuk aplikasi room booking.
// Setiap model punya toMap() (untuk disimpan ke SQLite)
// dan fromMap() (untuk membaca dari SQLite).

/// Mengubah DateTime menjadi teks 'yyyy-MM-dd' (format kolom `date`).
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class AppUser {
  final int? id; // null = belum disimpan ke database
  final String name;
  final String email;
  final String studentId; // string kosong = tidak diisi
  final String password;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.studentId,
    required this.password,
  });

  AppUser copyWith({String? name, String? studentId, String? password}) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      email: email,
      studentId: studentId ?? this.studentId,
      password: password ?? this.password,
    );
  }

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    // student_id UNIQUE: simpan NULL (bukan '') kalau kosong,
    // karena beberapa baris NULL boleh, tetapi beberapa '' akan bentrok.
    'student_id': studentId.isEmpty ? null : studentId,
    'password': password,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'] as int,
    name: map['name'] as String,
    email: map['email'] as String,
    studentId: (map['student_id'] ?? '') as String,
    password: map['password'] as String,
  );
}

class Room {
  final String id; // 'R01' .. 'R12'
  final String name;
  final String building;
  final int floor;
  final int capacity;
  final List<String> facilities;

  const Room({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    required this.capacity,
    required this.facilities,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'building': building,
    'floor': floor,
    'capacity': capacity,
    // fasilitas disimpan sebagai teks dipisah koma: "Projector,AC"
    'facilities': facilities.join(','),
  };

  factory Room.fromMap(Map<String, dynamic> map) => Room(
    id: map['id'] as String,
    name: map['name'] as String,
    building: map['building'] as String,
    floor: map['floor'] as int,
    capacity: map['capacity'] as int,
    facilities: (map['facilities'] as String)
        .split(',')
        .where((f) => f.isNotEmpty)
        .toList(),
  );
}

class Booking {
  final int? id; // null = belum disimpan ke database
  final String roomId;
  final int userId;
  final DateTime date; // hanya tanggal (00:00)
  final int startHour; // mis. 8  -> 08:00
  final int endHour; // mis. 10 -> 10:00
  final String purpose;
  final int attendees;
  final DateTime createdAt;
  final bool cancelled;

  const Booking({
    this.id,
    required this.roomId,
    required this.userId,
    required this.date,
    required this.startHour,
    required this.endHour,
    required this.purpose,
    required this.attendees,
    required this.createdAt,
    this.cancelled = false,
  });

  DateTime get start => DateTime(date.year, date.month, date.day, startHour);
  DateTime get end => DateTime(date.year, date.month, date.day, endHour);

  bool get isPast => end.isBefore(DateTime.now());

  bool get isOngoing {
    final now = DateTime.now();
    return !cancelled && !now.isBefore(start) && now.isBefore(end);
  }

  bool isSameDay(DateTime d) =>
      date.year == d.year && date.month == d.month && date.day == d.day;

  /// True kalau booking ini berbagi minimal satu jam dengan [s]–[e] pada [d].
  bool overlaps(DateTime d, int s, int e) =>
      isSameDay(d) && s < endHour && startHour < e;

  Booking copyWith({
    int? startHour,
    int? endHour,
    String? purpose,
    bool? cancelled,
  }) => Booking(
    id: id,
    roomId: roomId,
    userId: userId,
    date: date,
    startHour: startHour ?? this.startHour,
    endHour: endHour ?? this.endHour,
    purpose: purpose ?? this.purpose,
    attendees: attendees,
    createdAt: createdAt,
    cancelled: cancelled ?? this.cancelled,
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'room_id': roomId,
    'user_id': userId,
    'date': dateKey(date), // yyyy-MM-dd
    'start_hour': startHour,
    'end_hour': endHour,
    'purpose': purpose,
    'attendees': attendees,
    'created_at': createdAt.toIso8601String(),
    'cancelled': cancelled ? 1 : 0, // SQLite tidak punya tipe bool
  };

  factory Booking.fromMap(Map<String, dynamic> map) => Booking(
    id: map['id'] as int,
    roomId: map['room_id'] as String,
    userId: map['user_id'] as int,
    date: DateTime.parse(map['date'] as String),
    startHour: map['start_hour'] as int,
    endHour: map['end_hour'] as int,
    purpose: map['purpose'] as String,
    attendees: map['attendees'] as int,
    createdAt: DateTime.parse(map['created_at'] as String),
    cancelled: (map['cancelled'] as int) == 1,
  );
}

/// 12 ruangan tetap (R01–R12). Dimasukkan ke database SEKALI saja
/// saat database pertama kali dibuat (lihat DatabaseHelper._onCreate).
/// Pengguna tidak bisa menambah, mengubah, atau menghapus ruangan.
const List<Room> seedRooms = [
  Room(
    id: 'R01',
    name: 'Room A101',
    building: 'Building A',
    floor: 1,
    capacity: 40,
    facilities: ['Projector', 'AC', 'Whiteboard'],
  ),
  Room(
    id: 'R02',
    name: 'Room A102',
    building: 'Building A',
    floor: 1,
    capacity: 30,
    facilities: ['TV Screen', 'AC', 'Whiteboard'],
  ),
  Room(
    id: 'R03',
    name: 'Room A201',
    building: 'Building A',
    floor: 2,
    capacity: 60,
    facilities: ['Projector', 'AC', 'Sound System', 'Whiteboard'],
  ),
  Room(
    id: 'R04',
    name: 'Room A202',
    building: 'Building A',
    floor: 2,
    capacity: 45,
    facilities: ['Projector', 'AC', 'Whiteboard'],
  ),
  Room(
    id: 'R05',
    name: 'Room A301',
    building: 'Building A',
    floor: 3,
    capacity: 50,
    facilities: ['Projector', 'AC', 'Sound System'],
  ),
  Room(
    id: 'R06',
    name: 'Room B101',
    building: 'Building B',
    floor: 1,
    capacity: 40,
    facilities: ['Projector', 'AC', 'Whiteboard'],
  ),
  Room(
    id: 'R07',
    name: 'Computer Lab B105',
    building: 'Building B',
    floor: 1,
    capacity: 35,
    facilities: ['35 PCs', 'Projector', 'AC'],
  ),
  Room(
    id: 'R08',
    name: 'Computer Lab B201',
    building: 'Building B',
    floor: 2,
    capacity: 30,
    facilities: ['30 PCs', 'Projector', 'AC'],
  ),
  Room(
    id: 'R09',
    name: 'Meeting Room B301',
    building: 'Building B',
    floor: 3,
    capacity: 12,
    facilities: ['TV Screen', 'AC', 'Video Conference'],
  ),
  Room(
    id: 'R10',
    name: 'Meeting Room B302',
    building: 'Building B',
    floor: 3,
    capacity: 10,
    facilities: ['TV Screen', 'AC', 'Whiteboard'],
  ),
  Room(
    id: 'R11',
    name: 'Seminar Room C101',
    building: 'Building C',
    floor: 1,
    capacity: 80,
    facilities: ['Projector', 'AC', 'Sound System', 'Whiteboard'],
  ),
  Room(
    id: 'R12',
    name: 'Auditorium',
    building: 'Main Building',
    floor: 1,
    capacity: 200,
    facilities: ['Projector', 'AC', 'Sound System', 'Stage'],
  ),
];
