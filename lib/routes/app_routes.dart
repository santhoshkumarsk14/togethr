import 'package:flutter/material.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/signup_screen.dart';
import '../presentation/auth/forgot_password_screen.dart';
import '../presentation/couple_pairing_screen/couple_pairing_screen.dart';
import '../presentation/couple_pairing_screen/create_code_screen.dart';
import '../presentation/couple_pairing_screen/join_code_screen.dart';
import '../presentation/onboarding/shared_profile_setup_screen.dart';
import '../presentation/onboarding/pairing_confirmation_screen.dart';
import '../presentation/calendar_screen/calendar_screen.dart';
import '../presentation/vault_screen/vault_screen.dart';
import '../presentation/chat_screen/chat_screen.dart';
import '../presentation/home_dashboard/home_dashboard.dart';
import '../presentation/tasks_screen/tasks_screen.dart';
import '../presentation/finance/finance_dashboard_screen.dart';
import '../presentation/mood/mood_tracker_screen.dart';
import '../presentation/notifications/notification_screen.dart';
// Add more imports as you implement more screens

class AppRoutes {
  static const String initial = '/login';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String homeDashboard = '/home-dashboard';
  static const String couplePairingScreen = '/couple-pairing-screen';
  static const String coupleCreateCodeScreen = '/couple-create-code';
  static const String coupleJoinCodeScreen = '/couple-join-code';
  static const String sharedProfileSetup = '/shared-profile-setup';
  static const String pairingConfirmation = '/pairing-confirmation';
  static const String calendarScreen = '/calendar-screen';
  static const String vaultScreen = '/vault-screen';
  static const String chatScreen = '/chat-screen';
  static const String tasksScreen = '/tasks-screen';
  static const String financeDashboard = '/finance-dashboard';
  static const String moodTracker = '/mood-tracker';
  static const String notifications = '/notifications';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    signup: (context) => const SignupScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    homeDashboard: (context) => const HomeDashboard(),
    couplePairingScreen: (context) => const CouplePairingScreen(),
    coupleCreateCodeScreen: (context) => const CoupleCreateCodeScreen(),
    coupleJoinCodeScreen: (context) => const CoupleJoinCodeScreen(),
    sharedProfileSetup: (context) => const SharedProfileSetupScreen(),
    pairingConfirmation: (context) {
      // Get partner name from arguments or current user
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final partnerName = args?['partnerName'] ?? 'Your Partner';
      return PairingConfirmationScreen(partnerName: partnerName);
    },
    calendarScreen: (context) => const CalendarScreen(),
    vaultScreen: (context) => const VaultScreen(),
    chatScreen: (context) => const ChatScreen(),
    tasksScreen: (context) => const TasksScreen(),
    financeDashboard: (context) => const FinanceDashboardScreen(),
    moodTracker: (context) => const MoodTrackerScreen(),
    notifications: (context) => const NotificationScreen(),
    // Add more routes as you implement more screens
  };
}
