import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:flutter_application_1/core/database/database.dart';
import 'package:flutter_application_1/features/dashboard/presentation/dashboard_page.dart';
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

  testWidgets('personalizes dashboard and lineup with the active account', (
    tester,
  ) async {
    session.dispose();
    session = await createLoggedInTestSession(
      database,
      captainName: 'Hana Pratama',
      teamName: 'Harimau Utara',
      email: 'hana@example.com',
      phoneNumber: '081111111111',
    );
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );
    await _waitForDatabaseStreams(tester);

    expect(find.text('Harimau Utara'), findsNWidgets(2));
    expect(find.textContaining('Harimau Utara • 5 Starter'), findsOneWidget);
    expect(find.text('Hana Pratama'), findsOneWidget);
    expect(find.text('Kapten Hana Pratama'), findsOneWidget);
    expect(find.text('HU'), findsNWidgets(2));
    await _disposeWidgetTree(tester);
  });

  testWidgets('shows match, quick actions, lineup and bench', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );
    await _waitForDatabaseStreams(tester);

    expect(find.text('Garuda Muda FC'), findsNWidgets(2));
    expect(find.text('Pertandingan Terdekat'), findsOneWidget);
    expect(find.text('Apex Arena Court 2  •  Interlock'), findsOneWidget);
    expect(find.text('Sewa Lapangan'), findsOneWidget);
    expect(find.text('Cari Sparring'), findsOneWidget);
    expect(find.text('Lineup Pertandingan Besok'), findsOneWidget);
    expect(find.text('Dimas Anggara'), findsOneWidget);
    expect(find.text('Substitusi / Cadangan (9)'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('match action scrolls to the lineup section', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );
    await _waitForDatabaseStreams(tester);
    await tester.tap(find.text('Buka Tiket & Lineup'));
    await tester.pumpAndSettle();

    expect(find.text('Atur Lineup'), findsWidgets);
    expect(find.text('Substitusi / Cadangan (9)'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('booking navigation opens the court booking page', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.tap(find.byTooltip('BOOKING'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Lapangan'), findsOneWidget);
    expect(find.text('Ajak Lawan'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('Buat Tantangan opens booking with Open Match enabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.ensureVisible(find.text('Buat Tantangan'));
    await tester.tap(find.text('Buat Tantangan'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Lapangan'), findsOneWidget);
    expect(find.text('Mode Tantangan Terbuka (Open Match)'), findsOneWidget);
    expect(find.text('Publikasikan ke Feed Sparring'), findsOneWidget);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(find.text('Terbitkan Open Match'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('Roster Pemain opens the active team roster', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.ensureVisible(find.text('Roster Pemain'));
    await tester.tap(find.text('Roster Pemain'));
    await tester.pumpAndSettle();
    await _waitForDatabaseStreams(tester);

    expect(find.text('Roster Pemain'), findsOneWidget);
    expect(find.text('14 anggota terdaftar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dimas Anggara'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('roster-members-list')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('Dimas Anggara'), findsOneWidget);
    expect(find.text('Starter'), findsWidgets);
    expect(find.text('Cadangan'), findsWidgets);
    expect(find.text('+ Tambah Pemain'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pivot'));
    await tester.pumpAndSettle();
    expect(find.text('Dimas Anggara'), findsOneWidget);
    expect(find.text('Aldi Wahyudi'), findsNothing);
    await _disposeWidgetTree(tester);
  });

  testWidgets('adding a roster member updates the lineup substitutes', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );
    await tester.ensureVisible(find.text('Roster Pemain'));
    await tester.tap(find.text('Roster Pemain'));
    await tester.pumpAndSettle();
    await _waitForDatabaseStreams(tester);

    await tester.tap(find.text('+ Tambah Pemain'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Rafi Nugraha');
    await tester.enterText(find.byType(TextFormField).at(1), '23');
    await tester.ensureVisible(find.text('Simpan Pemain'));
    await tester.tap(find.text('Simpan Pemain'));
    await tester.pumpAndSettle();
    await _waitForDatabaseStreams(tester);

    await tester.scrollUntilVisible(
      find.text('Rafi Nugraha'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('roster-members-list')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    expect(find.text('Rafi Nugraha'), findsOneWidget);
    expect(find.text('15 anggota terdaftar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Substitusi / Cadangan (10)'), findsOneWidget);
    expect(find.text('15 anggota terdaftar'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('sparring navigation opens the match feed', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.tap(find.byTooltip('SPARRING'));
    await tester.pumpAndSettle();

    expect(find.text('FEED SPARRING'), findsOneWidget);
    expect(find.text('Elang Hitam FC'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('challenge status navigation opens accepted challenge status', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.tap(find.byTooltip('STATUS TANTANGAN'));
    await tester.pumpAndSettle();

    expect(find.text('Status Tantangan'), findsOneWidget);
    expect(find.text('TANTANGAN DISETUJUI'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('team navigation opens team profile', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.tap(find.byTooltip('TIM'));
    await tester.pumpAndSettle();

    expect(find.text('PROFIL & STATISTIK TIM'), findsOneWidget);
    expect(find.text('Garuda Muda FC'), findsNWidgets(2));
    await _disposeWidgetTree(tester);
  });

  testWidgets('notification button opens admin messages', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Pesan dari Admin'), findsOneWidget);
    expect(find.text('Pertandingan besok'), findsOneWidget);
    await _disposeWidgetTree(tester);
  });

  testWidgets('lineup editor can change formation', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const DashboardPage()),
    );

    await tester.ensureVisible(find.text('Atur Lineup'));
    await tester.tap(find.text('Atur Lineup'));
    await tester.pumpAndSettle();

    expect(find.text('Atur Lineup'), findsWidgets);
    await tester.tap(find.text('2–1–1'));
    await tester.ensureVisible(find.text('Simpan Lineup'));
    await tester.tap(find.text('Simpan Lineup'));
    await tester.pumpAndSettle();

    expect(find.text('2–1–1'), findsOneWidget);
    await _disposeWidgetTree(tester);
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
