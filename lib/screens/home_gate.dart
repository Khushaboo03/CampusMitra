import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../core/constants/app_constants.dart';
import 'admin/admin_dashboard_screen.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';
import 'teacher/teacher_dashboard_screen.dart';

class HomeGate extends StatelessWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final profile = auth.profile;

    final Widget target;
    if (profile == null) {
      target = const LoginScreen(key: ValueKey('login_screen'));
    } else {
      switch (profile.role) {
        case AppConstants.roleTeacher:
          target = const TeacherDashboardScreen(key: ValueKey('teacher_dashboard'));
          break;
        case AppConstants.roleAdmin:
          target = const AdminDashboardScreen(key: ValueKey('admin_dashboard'));
          break;
        default:
          target = const MainHomeScreen(key: ValueKey('main_home_screen'));
          break;
      }
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      child: target,
    );
  }
}
