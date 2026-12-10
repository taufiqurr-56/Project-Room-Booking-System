# UB Room Booking

Aplikasi Flutter untuk meminjam/booking ruang kelas di Universitas Bakrie.

## Fitur

- **Akun**: daftar (nama, NIM/ID opsional, email, password), login pakai email *atau* NIM, lupa/ganti password, edit profil, logout. Login tetap tersimpan saat aplikasi dibuka lagi.
- **Dashboard**: sapaan, jumlah booking mendatang, jumlah ruang yang kosong sekarang, daftar booking terdekat, dan pintasan ke ruangan.
- **Daftar ruangan**: cari berdasarkan nama, gedung, atau fasilitas; filter kapasitas dan "kosong sekarang".
- **Detail ruangan**: info ruangan dan fasilitas, jadwal per jam untuk 14 hari ke depan (hijau = kosong, merah = terisi, oranye = booking kamu). Ketuk slot kosong untuk langsung booking.
- **Form booking**: pilih ruangan, tanggal, jam mulai/selesai, jumlah peserta, keperluan. Ketersediaan dicek langsung saat mengisi form.
- **Aturan booking**: tidak boleh bentrok, jam 07:00–21:00, maksimal 30 hari ke depan, tidak boleh di waktu yang sudah lewat, dan jumlah peserta tidak boleh melebihi kapasitas.
- **Booking saya**: tab *Upcoming* (bisa dibatalkan) dan *History*.

Semua data (akun, ruangan, booking) disimpan di database SQLite (`sqflite`). Hanya id user yang sedang login yang disimpan di `shared_preferences`. Target utama: Android/iOS (Windows/Linux lewat `sqflite_common_ffi`; Web tidak didukung).

## Cara menjalankan

```bash
flutter pub get
flutter run            # pilih device: Android, iOS, Chrome, Windows, dll.
flutter test           # jalankan unit test logika booking
```

## Struktur kode

```
lib/
  main.dart               # entry point, memuat data, memilih halaman awal
  constants.dart          # warna & gaya teks
  models.dart             # AppUser, Room, Booking + daftar ruangan
  database/database_helper.dart  # SQLite: buat tabel, seed R01-R12, CRUD
  app_state.dart          # logika: auth, booking, aturan booking
  utils/format.dart       # format tanggal/jam
  widgets/common.dart     # komponen UI (field, tombol, kartu ruangan/booking)
  widgets/app_drawer.dart # menu samping
  screens/                # semua halaman
test/app_state_test.dart  # unit test
```

Ruangan (R01–R12) di-seed sekali saat database pertama dibuat, dari `seedRooms` di `lib/models.dart`. Kalau data ruangan diubah, hapus database lama (uninstall app / hapus data app) agar seed ulang.

## Catatan

Ini versi offline: data tersimpan di masing-masing perangkat, dan password disimpan tanpa enkripsi. Untuk dipakai banyak orang sekaligus (data booking bersama), `AppState` perlu dihubungkan ke backend, misalnya Firebase/Firestore atau REST API.
