import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/session/user_session.dart';
import '../features/auth/login/presentation/login_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';

class ApexFutsalApp extends StatelessWidget {
  const ApexFutsalApp({super.key, required this.session});

  final UserSession session;

  @override
  Widget build(BuildContext context) {
    return UserSessionScope(
      session: session,
      child: MaterialApp(
        title: 'Apex Futsal Arena',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: AnimatedBuilder(
          animation: session,
          builder: (context, _) {
            final user = session.currentUser;
            return user == null
                ? LoginPage(database: session.database)
                : DashboardPage(user: user);
          },
        ),
      ),
    );
  }
}
