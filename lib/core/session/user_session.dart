import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';

class UserSession extends ChangeNotifier {
  UserSession({required this.database, required this.preferences});

  static const _isLoggedInKey = 'isLoggedIn';
  static const _userIdKey = 'userId';

  final AppDatabase database;
  final SharedPreferences preferences;

  User? _currentUser;

  User? get currentUser => _currentUser;

  Future<void> restore() async {
    final isLoggedIn = preferences.getBool(_isLoggedInKey) ?? false;
    final userId = preferences.getInt(_userIdKey);
    if (!isLoggedIn || userId == null) {
      await _clearStoredSession();
      return;
    }

    final user = await database.userById(userId);
    if (user == null) {
      await _clearStoredSession();
      return;
    }

    _currentUser = user;
  }

  Future<void> signIn(User user) async {
    try {
      final userIdSaved = await preferences.setInt(_userIdKey, user.id);
      final loginStateSaved = await preferences.setBool(_isLoggedInKey, true);
      if (!userIdSaved || !loginStateSaved) {
        await _clearStoredSession();
        throw const SessionPersistenceException();
      }
    } on PlatformException {
      await _clearStoredSession();
      throw const SessionPersistenceException();
    } on MissingPluginException {
      await _clearStoredSession();
      throw const SessionPersistenceException();
    }

    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String captainName,
    required String teamName,
  }) async {
    final user = _currentUser;
    if (user == null) {
      throw StateError('Tidak ada user yang sedang login.');
    }

    final updated = await database.updateUserProfile(
      userId: user.id,
      captainName: captainName,
      teamName: teamName,
    );
    if (!updated) {
      throw StateError('Profil user tidak ditemukan di database.');
    }

    _currentUser = await database.userById(user.id);
    if (_currentUser == null) {
      throw StateError('Profil user gagal dimuat ulang dari database.');
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      final loginStateCleared = await preferences.setBool(
        _isLoggedInKey,
        false,
      );
      final userIdCleared = await preferences.remove(_userIdKey);
      if (!loginStateCleared || !userIdCleared) {
        throw const SessionPersistenceException();
      }
    } on PlatformException {
      throw const SessionPersistenceException();
    } on MissingPluginException {
      throw const SessionPersistenceException();
    }

    _currentUser = null;
    notifyListeners();
  }

  Future<void> _clearStoredSession() async {
    final loginStateCleared = await preferences.setBool(_isLoggedInKey, false);
    final userIdCleared = await preferences.remove(_userIdKey);
    if (!loginStateCleared || !userIdCleared) {
      throw const SessionPersistenceException();
    }
  }
}

class SessionPersistenceException implements Exception {
  const SessionPersistenceException();
}

class UserSessionScope extends InheritedNotifier<UserSession> {
  const UserSessionScope({
    super.key,
    required UserSession session,
    required super.child,
  }) : super(notifier: session);

  static UserSession of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<UserSessionScope>();
    assert(scope != null, 'UserSessionScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  static UserSession? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<UserSessionScope>()
        ?.notifier;
  }
}
