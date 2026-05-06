import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'onboarding/onboarding_screen.dart';
import 'auth/login_screen.dart';
import 'guest/home_screen.dart';
import 'owner/owner_dashboard.dart';
import 'admin/admin_dashboard.dart';
import 'guest/guest_home_shell.dart'; // تأكد من المسار الصحيح للملف

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          print('AuthWrapper loading');
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        print(
            'AuthWrapper user: ${authProvider.user?.email} authenticated: ${authProvider.isAuthenticated}');

        if (!authProvider.isAuthenticated) {
          return const OnboardingScreen();
        }

        // Role based routing
        if (authProvider.isAdmin) {
          print('Routing to AdminDashboard');
          return const AdminDashboard();
        } else if (authProvider.isOwner) {
          print('Routing to OwnerDashboard');
          return const OwnerDashboard();
        } else {
          print('Routing to GuestHomeShell'); // عدلنا الـ Print للتأكد
          return const GuestHomeShell(); // ✅ هذا هو التغيير المطلوب
        }
      },
    );
  }
}
