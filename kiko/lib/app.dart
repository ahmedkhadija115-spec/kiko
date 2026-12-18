import 'package:flutter/material.dart';

import 'screens/auth_page.dart';
import 'screens/dashboard_page.dart';
import 'screens/welcome_page.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_gate.dart';

class KikoCareApp extends StatelessWidget {
  const KikoCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KIKO CARE',
      theme: AppTheme.light,
      home: const AuthGate(),
      routes: {
        '/welcome': (_) => const WelcomePage(),
        '/login': (_) => const AuthPage(mode: AuthMode.login),
        '/register': (_) => const AuthPage(mode: AuthMode.register),
        '/dashboard': (_) => const AuthGuard(child: DashboardPage()),
      },
    );
  }
}
