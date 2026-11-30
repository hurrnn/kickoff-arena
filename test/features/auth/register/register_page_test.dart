import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/core/database/database.dart';
import 'package:flutter_application_1/app/apex_futsal_app.dart';
import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:flutter_application_1/features/auth/register/presentation/register_page.dart';
import '../../../support/test_database.dart';

void main() {
  late AppDatabase database;
  late UserSession session;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    database = createTestDatabase();
    session = await createTestSession(database);
  });

  tearDown(() async {
    session.dispose();
    await database.close();
  });

  testWidgets('shows captain registration form', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, RegisterPage(database: database)),
    );

    expect(find.text('Registrasi Kapten'), findsOneWidget);
    expect(find.text('Informasi Kapten & Skuad'), findsOneWidget);
    expect(find.text('Daftar & Buat Tim Sekarang'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(6));
  });

  testWidgets('validates required fields before registration', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, RegisterPage(database: database)),
    );

    await tester.ensureVisible(find.text('Daftar & Buat Tim Sekarang'));
    await tester.tap(find.text('Daftar & Buat Tim Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Nama kapten wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(find.text('Konfirmasi kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('registers an account and starts an active session', (
    tester,
  ) async {
    await tester.pumpWidget(ApexFutsalApp(session: session));
    await tester.ensureVisible(find.text('Daftar Tim Baru'));
    await tester.tap(find.text('Daftar Tim Baru'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Reza Pratama');
    await tester.enterText(fields.at(1), 'Garuda Muda FC');
    await tester.enterText(fields.at(2), '081234567890');
    await tester.enterText(fields.at(3), 'reza@example.com');
    await tester.enterText(fields.at(4), 'Apex123!');
    await tester.enterText(fields.at(5), 'Apex123!');
    await tester.ensureVisible(find.text('Daftar & Buat Tim Sekarang'));
    await tester.tap(find.text('Daftar & Buat Tim Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Pertandingan Terdekat'), findsOneWidget);
    expect(find.text('Akun berhasil dibuat. Selamat datang!'), findsOneWidget);
    expect(session.currentUser?.teamName, 'Garuda Muda FC');
    expect(
      await database.loginUser(
        identifier: 'reza@example.com',
        password: 'Apex123!',
      ),
      isNotNull,
    );
  });
}
