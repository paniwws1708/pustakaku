# PustakaKu
Aplikasi manajemen perpustakaan mini (Flutter + SQLite/sqflite). Project baru UAS PBM.

## Cara menjalankan
1. Install Flutter, lalu di folder ini jalankan: `flutter create .` (membuat folder android/ios/dll tanpa menimpa lib/ dan pubspec.yaml)
2. `flutter pub get`
3. `flutter run`

## Struktur folder
lib/
  main.dart
  database/database_helper.dart   (5 tabel + CRUD + peminjaman, pengembalian, denda)
  models/                         (user, category, book, member, loan)
  screens/                        (diisi pada tahap berikutnya)
  utils/constants.dart            (lama pinjam 7 hari, denda Rp1.000/hari)
docs/wireframe_pustakaku.png      (wireframe 12 halaman untuk laporan)

## Relasi tabel
categories 1--N books ; books 1--N loans ; members 1--N loans ; users berdiri sendiri (login petugas)
