import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/features/sparring/presentation/sparring_feed_page.dart';
import 'package:flutter_application_1/features/sparring/presentation/widgets/sparring_match_card.dart';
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

  testWidgets('shows invitations and an open-match creation action', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const SparringFeedPage()),
    );

    expect(find.text('FEED SPARRING'), findsOneWidget);
    expect(find.text('12 Ajakan Booking'), findsOneWidget);
    expect(find.text('Elang Hitam FC'), findsOneWidget);
    expect(find.text('Buat Open Match'), findsOneWidget);
    expect(find.textContaining('TANTANGAN TIM ANDA (OPEN)'), findsNothing);
    expect(find.textContaining('Tips:'), findsNothing);
    expect(find.text('SPARRING'), findsOneWidget);
  });

  testWidgets('search and filter update visible matches', (tester) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const SparringFeedPage()),
    );

    await tester.enterText(find.byType(TextField), 'Meteor Velocity');
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SparringMatchCard),
        matching: find.text('Meteor Velocity'),
      ),
      findsOneWidget,
    );
    expect(find.text('Elang Hitam FC'), findsNothing);
    expect(find.text('1 Ajakan Booking'), findsOneWidget);

    await tester.tap(find.text('Kalah Bayar'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada ajakan yang cocok.'), findsOneWidget);
  });

  testWidgets('accepting an invitation opens challenge status directly', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(session, const SparringFeedPage()),
    );

    await tester.tap(find.text('TERIMA AJAKAN').first);
    await tester.pumpAndSettle();

    expect(find.text('Status Tantangan'), findsOneWidget);
    expect(find.text('TANTANGAN DISETUJUI'), findsOneWidget);
    expect(
      find.text(
        'Kapten Reza Pratama telah menyetujui tantangan dan pembagian biaya.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('creates an open match using the active account team', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithTestSession(
        await createLoggedInTestSession(
          database,
          captainName: 'Nadia Putri',
          teamName: 'Elang Selatan',
          email: 'elang@example.com',
          phoneNumber: '081111111111',
        ),
        const SparringFeedPage(),
      ),
    );

    await tester.tap(find.text('Buat Open Match'));
    await tester.pumpAndSettle();

    final teamField = tester.widget<TextField>(
      find.descendant(
        of: find.byType(TextFormField).first,
        matching: find.byType(TextField),
      ),
    );
    expect(teamField.controller?.text, 'Elang Selatan');
    expect(teamField.readOnly, isTrue);

    await tester.tap(find.text('Terbitkan Tantangan'));
    await tester.pumpAndSettle();
    expect(find.text('Elang Selatan'), findsOneWidget);
    expect(find.text('13 Ajakan Booking'), findsOneWidget);
  });
}
