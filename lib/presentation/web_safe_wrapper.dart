import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'onboarding/onboarding_screen.dart';
import 'auth/login_screen.dart';
import 'guest/guest_home_shell.dart';

import 'owner/owner_dashboard.dart';
import 'admin/admin_dashboard.dart';

class WebSafeWrapper extends StatelessWidget {
  const WebSafeWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        if (!authProvider.isAuthenticated) {
          return const OnboardingScreen();
        }

        if (authProvider.isAdmin) {
          return const AdminDashboard();
        } else if (authProvider.isOwner) {
          return const OwnerDashboard();
        } else {
          return const GuestHomeShell();
        }
      },
    );
  }
}
