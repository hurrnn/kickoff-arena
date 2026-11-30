import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/features/booking/presentation/booking_page.dart';
import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:flutter_application_1/core/database/database.dart';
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
    await database.close();
  });

  testWidgets('shows court, schedule, opponent and calculated summary', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithTestSession(session, const BookingPage()));

    expect(find.text('Booking Lapangan'), findsOneWidget);
    expect(find.text('Futsal 35'), findsOneWidget);
    expect(find.text('Pilih Jadwal Main'), findsOneWidget);
    expect(find.text('Slot Waktu Pertandingan'), findsOneWidget);
    expect(find.text('Spartan Futsal Club'), findsOneWidget);
    expect(find.text('2 Slot'), findsOneWidget);
    expect(find.text('19:00 - 21:00'), findsOneWidget);
    expect(find.text('Total: Rp 200.000'), findsOneWidget);
  });

  testWidgets('updates duration and price when selecting a time slot', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithTestSession(session, const BookingPage()));

    final slot = find.bySemanticsLabel(RegExp('^18:00 sampai 19:00'));
    await tester.ensureVisible(slot);
    await tester.tap(slot);
    await tester.pumpAndSettle();

    expect(find.text('3 Slot'), findsNWidgets(2));
    expect(find.text('Total: Rp 300.000'), findsOneWidget);
  });

  testWidgets('changing date clears selected slots and disables invitation', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithTestSession(session, const BookingPage()));

    final dateCards = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label?.contains('slot tersedia') == true,
    );
    await tester.tap(dateCards.at(1));
    await tester.pumpAndSettle();

    expect(find.text('Pilih waktu'), findsOneWidget);
    expect(find.text('Total: Rp 0'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed,
      isNull,
    );
  });

  testWidgets('lets the user switch to another sample sparring opponent', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithTestSession(session, const BookingPage()));

    final changeOpponent = find.text('Cari / Ganti\nLawan');
    await tester.ensureVisible(changeOpponent);
    await tester.tap(changeOpponent);
    await tester.pumpAndSettle();
    final opponent = find.text('Rajawali Putih').last;
    await tester.ensureVisible(opponent);
    await tester.tap(opponent);
    await tester.pumpAndSettle();

    expect(find.text('Rajawali Putih'), findsOneWidget);
  });

  testWidgets('sends the booking invitation and opens the feed', (
    tester,
  ) async {
    await tester.pumpWidget(wrapWithTestSession(session, const BookingPage()));

    await tester.tap(find.text('Ajak Lawan'));
    await tester.pumpAndSettle();

    final booking = await database.select(database.bookings).getSingle();
    expect(booking.userId, session.currentUser!.id);
    expect(booking.teamName, 'Garuda Muda FC');
    expect(booking.captainName, 'Reza Pratama');
    expect(booking.opponentName, 'Spartan Futsal Club');
    expect(find.text('FEED SPARRING'), findsOneWidget);
    expect(find.text('13 Ajakan Booking'), findsOneWidget);
    expect(find.text('Mengajak Spartan Futsal Club'), findsOneWidget);
    expect(find.text('MENUNGGU RESPONS'), findsNWidgets(2));
  });
}
