import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:flutter_application_1/core/database/database.dart';
import 'support/test_database.dart';

void main() {
  late AppDatabase database;
  late SharedPreferences preferences;

  setUp(() async {
    database = createTestDatabase();
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  tearDown(() async {
    await database.close();
  });

  test('restores a stored user and clears the session on sign out', () async {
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

    final firstSession = UserSession(
      database: database,
      preferences: preferences,
    );
    await firstSession.signIn(user!);

    final restoredSession = UserSession(
      database: database,
      preferences: preferences,
    );
    await restoredSession.restore();

    expect(restoredSession.currentUser?.id, user.id);
    expect(restoredSession.currentUser?.teamName, 'Elang Selatan');
    expect(preferences.getBool('isLoggedIn'), isTrue);
    expect(preferences.getInt('userId'), user.id);

    await restoredSession.signOut();
    expect(restoredSession.currentUser, isNull);
    expect(preferences.getBool('isLoggedIn'), isFalse);
    expect(preferences.getInt('userId'), isNull);

    firstSession.dispose();
    restoredSession.dispose();
  });
}
