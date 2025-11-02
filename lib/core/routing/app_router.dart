import 'package:flutter/material.dart';

import '../../core/models/event.dart';
import '../../features/authentication/forgot_password/forgot_password_screen.dart';
import '../../features/authentication/login/login_screen.dart';
import '../../features/authentication/register/register_screen.dart';
import '../../features/events/creation/create_event_screen.dart';
import '../../features/events/detail/event_detail_screen.dart';
import '../../features/events/edit/edit_event_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/splash/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String home = '/home';
  static const String createEvent = '/events/create';
  static const String eventDetails = '/events/details';
  static const String editEvent = '/events/edit';
}

class AppRouter {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeShell());
      case AppRoutes.createEvent:
        return MaterialPageRoute(builder: (_) => const CreateEventScreen());
      case AppRoutes.eventDetails:
        final event = settings.arguments as Event?;
        return MaterialPageRoute(builder: (_) => EventDetailScreen(event: event));
      case AppRoutes.editEvent:
        final event = settings.arguments as Event?;
        return MaterialPageRoute(builder: (_) => EditEventScreen(event: event));
      default:
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} not found'),
            ),
          ),
        );
    }
  }
}
