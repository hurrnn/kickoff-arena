# AGENTS.md

## 1) Ringkasan project
- Aplikasi Flutter `flutter_application_1` berisi alur login/registrasi demo, dashboard kapten, dan halaman booking futsal dengan data contoh lokal.
- Target platform yang muncul di repo: Android, iOS, Web.
- Flutter/Dart: `sdk: ^3.12.2` di `pubspec.yaml`; Dart SDK dibatasi oleh Flutter.
- Product intent: `DESIGN.md` dan folder `design/` menunjukkan konsep `Apex Futsal Kinetic` untuk booking lapangan dan manajemen match; UI utama sudah dibangun, sedangkan integrasi backend belum termasuk scope.
- Dependency aktif saat ini: `flutter`, `google_fonts`; dev dependency: `flutter_test`, `flutter_lints`.

## 2) Struktur folder
- `lib/main.dart`: entry point aplikasi.
- `lib/app/`: konfigurasi aplikasi dan tema.
- `lib/core/`: theme dan widget bersama.
- `lib/features/auth/`: halaman login dan registrasi.
- `lib/features/dashboard/`: dashboard kapten dan data contoh lineup.
- `lib/features/booking/`: pemilihan tanggal, slot, lawan sparring, serta ringkasan harga.
- `android/`, `ios/`, `web/`: scaffold platform default dari `flutter create`.
- `design/`: mockup dan referensi desain visual, bukan bagian runtime aplikasi.
- `test/features/`: widget tests per fitur.
- `analysis_options.yaml`: lint rule aktif (menggunakan `flutter_lints`).
- `DESIGN.md`: sumber desain visual dan pattern produk.

## 3) Perintah penting
```bash
flutter pub get
flutter run
flutter run -d chrome
flutter analyze
flutter test
flutter test test/<file>.dart
flutter test test/<file>.dart --plain-name "<test name>"
dart format .
```
- `flutter pub outdated`: cek update dependency bila perlu.

## 4) Arsitektur & pola
- Fokus pengembangan saat ini adalah UI/UX; backend dan integrasi jaringan belum termasuk scope.
- State management: jangan menambahkan package state management. Gunakan state lokal widget hanya untuk interaksi presentasi yang diperlukan, seperti toggle password atau pilihan UI.
- Routing: tidak perlu menambahkan package atau sistem routing; gunakan halaman yang diperlukan langsung dari `MaterialApp`.
- Networking, persistence, dependency injection, dan layer `data`/`domain`/`services` belum digunakan dan tidak perlu ditambahkan untuk pekerjaan UI/UX.
- Pisahkan screen dan reusable widget secara modular; jangan menaruh seluruh UI di `main.dart`.
- Aturan penempatan file baru:
  - screen baru di `lib/screens/` atau folder feature yang sesuai
  - reusable widget di `lib/widgets/` atau `lib/features/.../widgets/`
  - shared config/theme di `lib/core/` atau `lib/theme/`
  - kelompokkan file berdasarkan fitur bila UI bertambah

## 5) Konvensi kode
- Prioritaskan `const` pada widget dan literal bila memungkinkan.
- Gunakan `StatelessWidget` / `StatefulWidget` sesuai kebutuhan; hindari state yang tidak perlu.
- Ikuti gaya default Flutter: pemisahan UI kecil, widget terstruktur, dan `MaterialApp`/`Scaffold` sebagai fondasi.
- Null safety wajib dipakai; hindari `late` tanpa alasan kuat.
- Untuk UI/form, tangani state interaksi dan validasi secara lokal; jangan menambahkan alur API atau simulasi backend tanpa kebutuhan.
- Format dengan `dart format .`; lint adalah sumber kebenaran utama.

## 6) Aturan UI
- Gunakan referensi dari `DESIGN.md` dan folder `design/` untuk kebutuhan visual dan branding, bukan style yang berubah-ubah.
- Warna utama yang teridentifikasi dari desain: `#0B1326` background, `#10B981` primary, `#4EDEA3` primary accent, `#94DE2D` secondary, `#DAE2FD` text utama.
- Typography: `Space Grotesk` untuk headline/label, `Plus Jakarta Sans` untuk body.
- Spacing dan radius mengikuti desain yang ada di `DESIGN.md`; bila membuat widget reusable, ekstrak ke komponen khusus agar tidak hardcode ulang di layar lain.
- Jangan menulis color/spacing bertabur di setiap widget; gunakan `Theme` atau helper style yang konsisten.

## 7) Testing
- Tidak ada `test/` folder atau suite aktif saat ini.
- Tambahkan widget tests ke `test/features/` untuk screen/komponen reusable dan interaksi penting.
- Jalankan spesifik: `flutter test test/<file>.dart`.
- Wajib tambah test bila:
  - menambah validasi form
  - merubah theme/visual contract yang penting
  - menambah interaksi UI yang memiliki state atau perilaku penting
  - memperbaiki regresi UI

## 8) Dependency
- Tambah package hanya bila memang dibutuhkan dan ada kebutuhan yang jelas.
- Cek: maintenance aktif, null safety, compatibility dengan Flutter SDK, ukuran package, dan alternatif yang lebih ringan.
- Untuk scope sekarang, hindari package state management, routing, networking, atau dependency backend.
- Jangan menambahkan `build_runner` atau code generation.
- Jangan menambah dependency untuk style/UI yang cukup dibuat dengan widget bawaan Flutter.
- Jika pakai package baru, update `pubspec.yaml` dan pastikan `flutter analyze` bersih.

## 9) Batasan (Do & Don't)
- Jangan ubah file generated platform secara sembarangan: `android/`, `ios/`, `web/` kecuali memang dibutuhkan untuk kebutuhan platform.
- Jangan mengganti `sdk: ^3.12.2` tanpa diskusi.
- Jangan menambahkan `build_runner` atau generator code.
- Jangan menambahkan API key / secret / token langsung ke repo.
- Jangan menghapus atau mengubah `DESIGN.md` tanpa kebutuhan spesifik.
- Jangan mengubah konfigurasi `flutter_lints` kecuali memang diperlukan dan disetujui.
- Jangan menambah state management, router, networking, persistence, atau data layer untuk pekerjaan UI/UX saat ini.
- Jangan menghapus akun dummy atau akun demo

## 10) Checklist sebelum selesai
- `flutter analyze` bersih
- `dart format .` sudah dijalankan
- `flutter test` lulus jika test ada
- tidak ada warning/new issues dari perubahan
- perubahan sesuai struktur `core` / `features` yang ada
- style mengikuti `AppTheme` dan `DESIGN.md`

## 11) Aturan Database Lokal (Drift / SQLite)
- **Database Engine:** Project ini menggunakan database lokal `drift` (SQLite) yang terpusat di `lib/database.dart` dengan file hasil generate `lib/database.g.dart`.
- **Proteksi Schema & Generated File:**
  - DILARANG mengedit file `lib/database.g.dart` secara manual.
  - Jangan mengubah nama kolom, tipe data, atau struktur tabel (`Users`, `Bookings`) di `lib/database.dart` tanpa instruksi eksplisit dari user, karena perubahan skema mewajibkan eksekusi ulang `dart run build_runner build`.
- **Integrasi & State:**
  - Gunakan instance `AppDatabase` yang sudah diinisialisasi di `main.dart` (hindari membuat instance `AppDatabase()` baru berulang-ulang di dalam widget agar tidak terjadi *database lock* atau *memory leak*).
  - Pastikan setiap operasi database bersifat `async` dan menggunakan `if (!context.mounted) return;` sebelum memanggil `Navigator` atau `ScaffoldMessenger`.
- **Validasi:** Wajib pastikan `flutter analyze` bersih dari error dan warning setiap kali selesai mengubah kode.