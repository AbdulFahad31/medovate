import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/patient_home_screen.dart';
import '../screens/home/doctor_home_screen.dart';
import '../screens/splash_screen.dart';
import '../services/auth_service.dart';

class RouteConfig {
  static final AuthService _authService = AuthService();

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/patient-home',
        builder: (context, state) => const PatientHomeScreen(),
      ),
      GoRoute(
        path: '/doctor-home',
        builder: (context, state) => const DoctorHomeScreen(),
      ),
    ],
    redirect: (context, state) async {
      // Basic redirection logic can be added here
      // For detailed auth redirection, we verify functionality in SplashScreen
      return null;
    },
  );
}
