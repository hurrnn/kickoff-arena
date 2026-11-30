import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/app/apex_futsal_app.dart';
import 'package:flutter_application_1/core/database/database.dart';
import 'package:flutter_application_1/features/auth/login/presentation/login_page.dart';
import 'package:flutter_application_1/core/session/user_session.dart';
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

  testWidgets('starts on the captain login screen', (tester) async {
    await tester.pumpWidget(ApexFutsalApp(session: session));

    expect(find.text('Selamat Datang, Kapten!'), findsOneWidget);
    expect(find.text('Email atau No. WhatsApp'), findsOneWidget);
    expect(find.text('Masuk sebagai Kapten'), findsOneWidget);
    expect(find.text('Akun Demo'), findsNothing);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('does not prefill demo credentials', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, LoginPage(database: database)),
    );

    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.first).controller?.text,
      isEmpty,
    );
    expect(tester.widget<TextFormField>(fields.last).controller?.text, isEmpty);
  });

  testWidgets('validates login identifier and password', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, LoginPage(database: database)),
    );

    await tester.ensureVisible(find.text('Masuk sebagai Kapten'));
    await tester.tap(find.text('Masuk sebagai Kapten'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau nomor WhatsApp wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('accepts a registered account and opens its dashboard', (
    tester,
  ) async {
    await database.registerUser(
      captainName: 'Reza Pratama',
      teamName: 'Harimau Utara FC',
      email: 'reza@example.com',
      phoneNumber: '081234567890',
      password: 'Apex123!',
    );
    await tester.pumpWidget(ApexFutsalApp(session: session));

    await tester.enterText(
      find.byType(TextFormField).first,
      'reza@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'Apex123!');

    await tester.ensureVisible(find.text('Masuk sebagai Kapten'));
    await tester.tap(find.text('Masuk sebagai Kapten'));
    await tester.pumpAndSettle();

    expect(find.text('Harimau Utara FC'), findsNWidgets(2));
    expect(find.text('HU'), findsNWidgets(2));
    expect(find.text('Kapten Reza Pratama'), findsOneWidget);
    expect(find.text('Pertandingan Terdekat'), findsOneWidget);
  });

  testWidgets('restored login session opens the dashboard automatically', (
    tester,
  ) async {
    await database.registerUser(
      captainName: 'Nadia Putri',
      teamName: 'Elang Selatan',
      email: 'nadia@example.com',
      phoneNumber: '081234567890',
      password: 'Apex123!',
    );
    final user = await database.loginUser(
      identifier: 'nadia@example.com',
      password: 'Apex123!',
    );
    expect(user, isNotNull);
    await session.signIn(user!);

    final restoredSession = UserSession(
      database: database,
      preferences: session.preferences,
    );
    await restoredSession.restore();
    await tester.pumpWidget(ApexFutsalApp(session: restoredSession));

    expect(find.text('Pertandingan Terdekat'), findsOneWidget);
    expect(find.text('Elang Selatan'), findsNWidgets(2));
    restoredSession.dispose();
  });

  testWidgets('rejects credentials that do not match a registered account', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, LoginPage(database: database)),
    );

    final identifierField = find.byType(TextFormField).first;
    final passwordField = find.byType(TextFormField).last;
    await tester.enterText(identifierField, 'kapten@apexfutsal.id');
    await tester.enterText(passwordField, 'password-salah');
    await tester.ensureVisible(find.text('Masuk sebagai Kapten'));
    await tester.tap(find.text('Masuk sebagai Kapten'));
    await tester.pump();

    expect(
      find.text('Email/nomor WhatsApp atau kata sandi salah.'),
      findsOneWidget,
    );
  });

  testWidgets('opens registration and returns to login', (tester) async {
    await tester.pumpWidget(ApexFutsalApp(session: session));

    await tester.ensureVisible(find.text('Daftar Tim Baru'));
    await tester.tap(find.text('Daftar Tim Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Registrasi Kapten'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk ke Akun'));
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang, Kapten!'), findsOneWidget);
  });
}
