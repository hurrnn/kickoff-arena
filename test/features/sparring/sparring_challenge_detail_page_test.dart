import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:flutter_application_1/features/sparring/presentation/sparring_challenge_detail_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows challenge status, matchup and split bill', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SparringChallengeDetailPage()),
    );

    expect(find.text('Status Tantangan'), findsOneWidget);
    expect(find.text('MENUNGGU KONFIRMASI LAWAN'), findsOneWidget);
    expect(find.text('Garuda Muda'), findsOneWidget);
    expect(find.text('Spartan FC'), findsOneWidget);
    expect(find.text('Transparansi Split-Bill'), findsOneWidget);
    expect(find.text('Rp 100.000'), findsNWidgets(2));
    expect(find.text('QRIS, Virtual Account, & E-Wallet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('explains that payment confirmation is not connected', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SparringChallengeDetailPage()),
    );

    final confirmButton = find.text('Konfirmasi Sudah Bayar');
    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pump();

    expect(
      find.text('Konfirmasi pembayaran belum terhubung ke layanan.'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
