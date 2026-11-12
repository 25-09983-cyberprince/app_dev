import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_background.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/dashboard/screens/dashboard_shell.dart';

class CanossaFacultySyncApp extends StatelessWidget {
  const CanossaFacultySyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        body: AppBackground(
          child: Consumer<AuthController>(
            builder: (context, auth, _) {
              if (auth.isInitializing) {
                return const Center(
                  key: ValueKey('splash'),
                  child: CircularProgressIndicator(color: Colors.white),
                );
              }
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: auth.isLoggedIn
                    ? const DashboardShell(key: ValueKey('dashboard'))
                    : const LoginScreen(key: ValueKey('login')),
              );
            },
          ),
        ),
      ),
    );
  }
}
