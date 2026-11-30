# Apex Futsal Arena

Aplikasi Flutter mobile-first untuk booking lapangan futsal dan mengelola pertandingan. UI mengikuti design system Apex Futsal Kinetic di [DESIGN.md](DESIGN.md).

## Fitur saat ini

- Login kapten dan registrasi tim.
- Dashboard kapten dengan jadwal pertandingan, aksi cepat, formasi starter, dan pemain cadangan.
- Booking lapangan dengan pilihan tanggal, slot waktu, ringkasan harga, dan lawan sparring.
- Feed sparring dengan pencarian, filter lawan, tantangan lokal, dan konfirmasi minat.
- Data dashboard dan booking bersifat lokal; pemesanan, sparring, notifikasi, dan pengelolaan lineup belum terhubung ke backend.

## Struktur

```text
lib/
  app/                 # Konfigurasi aplikasi
  core/theme/          # Warna dan tema bersama
  features/
    auth/              # Login dan registrasi
    dashboard/         # Model contoh dan UI dashboard
    booking/           # Pemilihan tanggal, slot, lawan sparring, dan ringkasan
    sparring/          # Feed tantangan dan pencarian lawan sparring
test/
  features/            # Widget tests per fitur
```

Setiap fitur menempatkan layar di `presentation/`, komponen UI di `presentation/widgets/`, dan model khusus fitur di `models/`. `main.dart` tetap menjadi entry point aplikasi.

## Menjalankan

```bash
flutter pub get
flutter run
```

Dashboard dibuka setelah login demo berhasil. Untuk memvalidasi proyek:

```bash
flutter analyze
flutter test
```
