import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/resume/resume_form_screen.dart';
import '../screens/resume/ai_suggestion_screen.dart';
import '../screens/resume/template_screen.dart';
import '../screens/resume/preview_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String resumeForm = '/resume-form';
  static const String aiSuggestion = '/ai-suggestion';
  static const String templates = '/templates';
  static const String preview = '/preview';
  static const String profile = '/profile';
  static const String notifications = '/notifications';
  
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
        
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
        
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
        
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
        
      case resumeForm:
        return MaterialPageRoute(builder: (_) => const ResumeFormScreen());
        
      case aiSuggestion:
        // Get arguments passed to the route
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AISuggestionScreen(
            fieldType: args?['fieldType'] ?? 'summary',
            jobTitle: args?['jobTitle'],
            company: args?['company'],
            currentContent: args?['currentContent'],
          ),
        );
        
      case templates:
        return MaterialPageRoute(builder: (_) => const TemplateScreen());
        
      case preview:
           return MaterialPageRoute(
    builder: (_) => const PreviewScreen(),
    settings: settings, // Pass the settings to access arguments
  );
        
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
        
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
        
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Route not found'),
            ),
          ),
        );
    }
  }
}