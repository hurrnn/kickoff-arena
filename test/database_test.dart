import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/core/database/database.dart';
import 'support/test_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = createTestDatabase();
  });

  tearDown(() async {
    await database.close();
  });

  test('registers accounts and logs in by email or phone', () async {
    final registered = await database.registerUser(
      captainName: 'Reza Pratama',
      teamName: 'Garuda Muda FC',
      email: 'CAPTAIN@example.com',
      phoneNumber: '0812 3456 7890',
      password: 'Apex123!',
    );

    expect(registered, isTrue);
    expect(
      (await database.loginUser(
        identifier: 'captain@example.com',
        password: 'Apex123!',
      ))?.teamName,
      'Garuda Muda FC',
    );
    expect(
      (await database.loginUser(
        identifier: '0812-3456-7890',
        password: 'Apex123!',
      ))?.captainName,
      'Reza Pratama',
    );
  });

  test('rejects duplicate accounts and incorrect passwords', () async {
    await database.registerUser(
      captainName: 'Reza Pratama',
      teamName: 'Garuda Muda FC',
      email: 'captain@example.com',
      phoneNumber: '081234567890',
      password: 'Apex123!',
    );

    expect(
      await database.registerUser(
        captainName: 'Other Captain',
        teamName: 'Other Team',
        email: 'CAPTAIN@example.com',
        phoneNumber: '089999999999',
        password: 'Another123!',
      ),
      isFalse,
    );
    expect(
      await database.loginUser(
        identifier: 'captain@example.com',
        password: 'wrong-password',
      ),
      isNull,
    );
  });

  test('stores only a salted password hash', () async {
    const password = 'Apex123!';
    await database.registerUser(
      captainName: 'Reza Pratama',
      teamName: 'Garuda Muda FC',
      email: 'captain@example.com',
      phoneNumber: '081234567890',
      password: password,
    );

    final user = await database.select(database.users).getSingle();
    expect(user.passwordHash, isNot(password));
    expect(user.passwordSalt, isNotEmpty);
  });

  test('stores bookings with the active account identity', () async {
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

    await database.createBooking(
      user: user!,
      venue: 'Futsal 35',
      bookingDate: DateTime(2026, 11, 24),
      startTime: '19:00',
      endTime: '21:00',
      totalPrice: 200000,
      opponentName: 'Spartan Futsal Club',
    );

    final booking = await database.select(database.bookings).getSingle();
    expect(booking.userId, user.id);
    expect(booking.captainName, user.captainName);
    expect(booking.teamName, user.teamName);
    expect(booking.totalPrice, 200000);
    expect(booking.status, 'pending');
  });

  test('stores players per user and supports roster CRUD', () async {
    await database.registerUser(
      captainName: 'First Captain',
      teamName: 'First Team',
      email: 'first@example.com',
      phoneNumber: '081111111111',
      password: 'Apex123!',
    );
    await database.registerUser(
      captainName: 'Second Captain',
      teamName: 'Second Team',
      email: 'second@example.com',
      phoneNumber: '082222222222',
      password: 'Apex123!',
    );
    final firstUser = await database.loginUser(
      identifier: 'first@example.com',
      password: 'Apex123!',
    );
    final secondUser = await database.loginUser(
      identifier: 'second@example.com',
      password: 'Apex123!',
    );
    expect(firstUser, isNotNull);
    expect(secondUser, isNotNull);

    final playerId = await database.addPlayer(
      userId: firstUser!.id,
      name: '  Dimas Anggara  ',
      jerseyNumber: 9,
      position: 'Pivot',
    );
    var firstRoster = await database.watchPlayersByUser(firstUser.id).first;
    expect(firstRoster, hasLength(1));
    expect(firstRoster.single.name, 'Dimas Anggara');
    expect(firstRoster.single.isStarter, isFalse);
    expect(await database.watchPlayersByUser(secondUser!.id).first, isEmpty);

    expect(
      await database.updatePlayer(
        playerId: playerId,
        name: 'Dimas Baru',
        jerseyNumber: 10,
        position: 'Flank',
        isStarter: true,
      ),
      isTrue,
    );
    firstRoster = await database.watchPlayersByUser(firstUser.id).first;
    expect(firstRoster.single.name, 'Dimas Baru');
    expect(firstRoster.single.jerseyNumber, 10);
    expect(firstRoster.single.position, 'Flank');
    expect(firstRoster.single.isStarter, isTrue);

    expect(await database.deletePlayer(playerId), 1);
    expect(await database.watchPlayersByUser(firstUser.id).first, isEmpty);
    expect(await database.deletePlayer(playerId), 0);
  });
}
