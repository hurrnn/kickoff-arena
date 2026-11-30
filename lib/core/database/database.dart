import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get captainName => text()();
  TextColumn get teamName => text()();
  TextColumn get email => text().unique()();
  TextColumn get phoneNumber => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get passwordSalt => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Bookings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get captainName => text()();
  TextColumn get teamName => text()();
  TextColumn get venue => text()();
  DateTimeColumn get bookingDate => dateTime()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  IntColumn get totalPrice => integer()();
  TextColumn get opponentName => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()();
  IntColumn get jerseyNumber => integer()();
  TextColumn get position => text()();
  BoolColumn get isStarter => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Users, Bookings, Players])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : super(
        driftDatabase(
          name: 'apex_futsal',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(bookings);
      }
      if (from < 3) {
        await migrator.createTable(players);
      }
    },
  );

  Stream<List<Player>> watchPlayersByUser(int userId) {
    return (select(players)
          ..where((player) => player.userId.equals(userId))
          ..orderBy([
            (player) => OrderingTerm.asc(player.jerseyNumber),
            (player) => OrderingTerm.asc(player.name),
          ]))
        .watch();
  }

  Future<int> addPlayer({
    required int userId,
    required String name,
    required int jerseyNumber,
    required String position,
    bool isStarter = false,
  }) {
    return into(players).insert(
      PlayersCompanion.insert(
        userId: userId,
        name: name.trim(),
        jerseyNumber: jerseyNumber,
        position: position,
        isStarter: Value(isStarter),
      ),
    );
  }

  Future<bool> updatePlayer({
    required int playerId,
    required String name,
    required int jerseyNumber,
    required String position,
    required bool isStarter,
  }) async {
    final updatedRows =
        await (update(
          players,
        )..where((player) => player.id.equals(playerId))).write(
          PlayersCompanion(
            name: Value(name.trim()),
            jerseyNumber: Value(jerseyNumber),
            position: Value(position),
            isStarter: Value(isStarter),
          ),
        );
    return updatedRows == 1;
  }

  Future<int> deletePlayer(int playerId) {
    return (delete(
      players,
    )..where((player) => player.id.equals(playerId))).go();
  }

  Future<bool> registerUser({
    required String captainName,
    required String teamName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedPhone = _normalizePhone(phoneNumber);
    final existingUser =
        await (select(users)..where(
              (user) =>
                  user.email.equals(normalizedEmail) |
                  user.phoneNumber.equals(normalizedPhone),
            ))
            .getSingleOrNull();
    if (existingUser != null) {
      return false;
    }

    final salt = _createSalt();
    await into(users).insert(
      UsersCompanion.insert(
        captainName: captainName.trim(),
        teamName: teamName.trim(),
        email: normalizedEmail,
        phoneNumber: normalizedPhone,
        passwordHash: _hashPassword(password, salt),
        passwordSalt: salt,
      ),
    );
    return true;
  }

  Future<User?> loginUser({
    required String identifier,
    required String password,
  }) async {
    final input = identifier.trim();
    final isEmail = input.contains('@');
    final user =
        await (select(users)..where(
              (user) => isEmail
                  ? user.email.equals(input.toLowerCase())
                  : user.phoneNumber.equals(_normalizePhone(input)),
            ))
            .getSingleOrNull();
    if (user == null ||
        !_verifyPassword(password, user.passwordSalt, user.passwordHash)) {
      return null;
    }
    return user;
  }

  Future<User?> userById(int id) {
    return (select(
      users,
    )..where((user) => user.id.equals(id))).getSingleOrNull();
  }

  Future<bool> updateUserProfile({
    required int userId,
    required String captainName,
    required String teamName,
  }) async {
    final updatedRows =
        await (update(users)..where((user) => user.id.equals(userId))).write(
          UsersCompanion(
            captainName: Value(captainName.trim()),
            teamName: Value(teamName.trim()),
          ),
        );
    return updatedRows == 1;
  }

  Future<int> createBooking({
    required User user,
    required String venue,
    required DateTime bookingDate,
    required String startTime,
    required String endTime,
    required int totalPrice,
    required String opponentName,
  }) {
    return into(bookings).insert(
      BookingsCompanion.insert(
        userId: user.id,
        captainName: user.captainName,
        teamName: user.teamName,
        venue: venue,
        bookingDate: bookingDate,
        startTime: startTime,
        endTime: endTime,
        totalPrice: totalPrice,
        opponentName: opponentName,
      ),
    );
  }

  static String _normalizePhone(String value) {
    return value.replaceAll(RegExp(r'[\s()-]'), '');
  }

  static String _createSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  static String _hashPassword(String password, String encodedSalt) {
    const iterations = 120000;
    const keyLength = 32;
    final passwordBytes = utf8.encode(password);
    final salt = base64Decode(encodedSalt);
    final hmac = Hmac(sha256, passwordBytes);
    final block = Uint8List(salt.length + 4)..setRange(0, salt.length, salt);
    block[block.length - 1] = 1;

    var u = hmac.convert(block).bytes;
    final derivedKey = Uint8List.fromList(u);
    for (var iteration = 1; iteration < iterations; iteration++) {
      u = hmac.convert(u).bytes;
      for (var index = 0; index < keyLength; index++) {
        derivedKey[index] ^= u[index];
      }
    }
    return base64Encode(derivedKey);
  }

  static bool _verifyPassword(
    String password,
    String salt,
    String expectedHash,
  ) {
    final actual = base64Decode(_hashPassword(password, salt));
    final expected = base64Decode(expectedHash);
    if (actual.length != expected.length) {
      return false;
    }

    var difference = 0;
    for (var index = 0; index < actual.length; index++) {
      difference |= actual[index] ^ expected[index];
    }
    return difference == 0;
  }
}
