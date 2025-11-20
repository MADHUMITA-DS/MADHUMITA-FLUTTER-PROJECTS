import 'package:flutter/material.dart';

import 'pages/add_goal.dart';
import 'pages/dashboard_page.dart';
import 'pages/delete_goal.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/signup_page.dart';
import 'pages/update_goal.dart';
import 'pages/view_goals.dart';

void main() {
  runApp(const SavingsGoalApp());
}

class SavingsGoalApp extends StatelessWidget {
  const SavingsGoalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Savings Goal Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[200],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/home': (context) => const HomePage(),
        '/dashboard': (context) => const DashboardPage(),
        '/add_goal': (context) => const AddGoalPage(),
        '/view_goals': (context) => const ViewGoalsPage(),
        '/update_goal': (context) => const UpdateGoalPage(),
        '/delete_goal': (context) => const DeleteGoalPage(),
      },
      onGenerateRoute: (settings) {
        // fallback for unknown routes
        return MaterialPageRoute(builder: (_) => const LoginPage());
      },
    );
  }
}
