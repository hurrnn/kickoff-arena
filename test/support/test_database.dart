import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter_application_1/core/database/database.dart';
import 'package:flutter_application_1/core/session/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppDatabase createTestDatabase() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

Future<UserSession> createTestSession(AppDatabase database) async {
  SharedPreferences.setMockInitialValues({});
  return UserSession(
    database: database,
    preferences: await SharedPreferences.getInstance(),
  );
}

Future<UserSession> createLoggedInTestSession(
  AppDatabase database, {
  String captainName = 'Reza Pratama',
  String teamName = 'Garuda Muda FC',
  String email = 'test@example.com',
  String phoneNumber = '081234567890',
}) async {
  final session = await createTestSession(database);
  final userId = await database
      .into(database.users)
      .insert(
        UsersCompanion.insert(
          captainName: captainName,
          teamName: teamName,
          email: email,
          phoneNumber: phoneNumber,
          passwordHash: 'test-hash',
          passwordSalt: 'test-salt',
        ),
      );
  final user = await database.userById(userId);
  if (user == null) {
    throw StateError('Test user was not created.');
  }
  await session.signIn(user);
  const players = [
    (name: 'Dimas Anggara', number: 9, position: 'Pivot', starter: true),
    (name: 'Aldi Wahyudi', number: 7, position: 'Flank', starter: true),
    (name: 'Bagus Prasetyo', number: 4, position: 'Anchor', starter: true),
    (name: 'Kevin Sanjaya', number: 1, position: 'GK', starter: true),
    (name: 'Rian M.', number: 12, position: 'Flank', starter: false),
    (name: 'Fajar S.', number: 5, position: 'Anchor', starter: false),
    (name: 'Danu K.', number: 17, position: 'Flank', starter: false),
    (name: 'Aris T.', number: 22, position: 'GK', starter: false),
    (name: 'Vino Saputra', number: 18, position: 'Pivot', starter: false),
    (name: 'Farhan Akbar', number: 11, position: 'Flank', starter: false),
    (name: 'Ilham Ramadhan', number: 14, position: 'Anchor', starter: false),
    (name: 'Yusuf Maulana', number: 8, position: 'GK', starter: false),
    (name: 'Tegar Prakoso', number: 16, position: 'Flank', starter: false),
  ];
  for (final player in players) {
    await database.addPlayer(
      userId: user.id,
      name: player.name,
      jerseyNumber: player.number,
      position: player.position,
      isStarter: player.starter,
    );
  }
  await database.addPlayer(
    userId: user.id,
    name: captainName,
    jerseyNumber: 10,
    position: 'Flank',
    isStarter: true,
  );
  return session;
}

Widget wrapWithTestSession(UserSession session, Widget home) {
  return UserSessionScope(
    session: session,
    child: MaterialApp(home: home),
  );
}
