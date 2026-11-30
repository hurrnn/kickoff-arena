import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/app/apex_futsal_app.dart';
import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:flutter_application_1/core/database/database.dart';
import 'package:flutter_application_1/features/team/presentation/team_profile_page.dart';
import '../../support/test_database.dart';

void main() {
  late AppDatabase database;
  late UserSession session;

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    database = createTestDatabase();
    session = await createLoggedInTestSession(database);
  });

  tearDown(() async {
    session.dispose();
    await database.close();
  });

  testWidgets('shows team profile information and statistics', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const TeamProfilePage()),
    );

    expect(find.text('PROFIL & STATISTIK TIM'), findsOneWidget);
    expect(find.text('Garuda Muda FC'), findsNWidgets(2));
    expect(find.text('PERFORMA TIM'), findsOneWidget);
    expect(find.text('66,7%'), findsOneWidget);
    expect(find.byTooltip('TIM'), findsOneWidget);
  });

  testWidgets('switches between profile tabs', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const TeamProfilePage()),
    );

    await tester.ensureVisible(find.text('Stats'));
    await tester.tap(find.text('Stats'));
    await tester.pump();

    expect(find.text('STATISTIK LENGKAP'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pump();

    expect(find.text('vs Thunder FC - 5 - 3'), findsOneWidget);
  });

  testWidgets('can edit the team profile', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const TeamProfilePage()),
    );

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    final nameField = find.widgetWithText(TextField, 'Garuda Muda FC');
    await tester.enterText(nameField, 'Garuda Baru FC');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Garuda Baru FC'), findsNWidgets(2));
    expect(session.currentUser?.teamName, 'Garuda Baru FC');
    expect(
      (await database.userById(session.currentUser!.id))?.teamName,
      'Garuda Baru FC',
    );
  });

  testWidgets('can open roster and team notifications', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const TeamProfilePage()),
    );

    await tester.tap(find.text('Kelola Roster'));
    await tester.pumpAndSettle();
    await _waitForDatabaseStreams(tester);
    expect(find.text('Roster Garuda Muda FC'), findsOneWidget);
    expect(find.text('Tambah Pemain'), findsOneWidget);
    await tester.tap(find.text('Tambah Pemain'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Rizky Pratama');
    await tester.enterText(find.byType(TextFormField).at(1), '23');
    await tester.tap(find.text('Simpan Pemain'));
    await tester.pumpAndSettle();
    await _waitForDatabaseStreams(tester);
    expect(find.text('Rizky Pratama'), findsOneWidget);
    expect(find.text('15 anggota terdaftar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Pesan dari Admin'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('can open tournament and match details', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const TeamProfilePage()),
    );

    await tester.scrollUntilVisible(
      find.text('View Tournament'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('View Tournament'));
    await tester.pumpAndSettle();
    expect(find.text('View Tournament Bracket'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('vs Thunder FC - 5 - 3'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('vs Thunder FC - 5 - 3'));
    await tester.pumpAndSettle();
    expect(find.text('Lapangan: Apex Futsal Arena'), findsOneWidget);
  });

  testWidgets('logout clears the session and returns to login', (tester) async {
    await tester.pumpWidget(ApexFutsalApp(session: session));

    await tester.tap(find.byTooltip('TIM'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar dari akun'));
    await tester.pumpAndSettle();

    expect(session.currentUser, isNull);
    expect(find.text('Selamat Datang, Kapten!'), findsOneWidget);
    expect(find.text('Masuk sebagai Kapten'), findsOneWidget);
  });
}

Future<void> _waitForDatabaseStreams(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
}

Future<void> _disposeWidgetTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump();
}
