import 'package:flutter/material.dart';
import 'splash_screen.dart'; // Import SplashScreen
import 'register_screen.dart';
import 'login_screen.dart';
import 'transactions_screen.dart';
import 'reports_screen.dart';
import 'budget_screen.dart';
import 'profile_screen.dart';

// Unified Colors
final Color bgColor = const Color(0xFFF5F6FA);
final Color cardColor = Colors.white;
final Color primaryText = const Color(0xFF111111);
final Color accentColor = const Color(0xFF1E3A8A);
final Color secondaryText = const Color(0xFF6B7280);

// Unified Theme
final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: bgColor,
  fontFamily: 'Montserrat',
  primaryColor: accentColor,
  textTheme: TextTheme(
    bodyLarge: TextStyle(color: primaryText),
    bodyMedium: TextStyle(color: primaryText),
    titleLarge: TextStyle(fontWeight: FontWeight.bold, color: primaryText),
  ),
  inputDecorationTheme: InputDecorationTheme(
    labelStyle: TextStyle(color: secondaryText),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: secondaryText),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: accentColor, width: 2),
    ),
  ),
  cardTheme: CardThemeData(
    color: cardColor,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: accentColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Montserrat',
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
  ),
);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finance App',
      theme: appTheme,
      // Start with SplashScreen
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/register': (context) => const RegisterScreen(),
        '/login': (context) => const LoginScreen(),
        '/transactions': (context) => const TransactionsScreen(),
        '/reports': (context) => const ReportsScreen(),
        '/budget': (context) => const BudgetScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
