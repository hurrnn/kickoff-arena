import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/apex_futsal_app.dart';
import 'core/database/database.dart';
import 'core/session/user_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final preferences = await SharedPreferences.getInstance();
  final session = UserSession(database: database, preferences: preferences);
  await session.restore();
  runApp(ApexFutsalApp(session: session));
}
