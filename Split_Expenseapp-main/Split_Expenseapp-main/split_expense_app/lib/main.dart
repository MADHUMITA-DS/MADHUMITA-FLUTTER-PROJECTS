import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/screens/login_page.dart'; // Make sure this path is correct

void main() {
  runApp(const SplitExpenseApp());
}

class SplitExpenseApp extends StatelessWidget {
  const SplitExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Split Expense App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorSchemeSeed: const Color(0xFF7E57C2),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorSchemeSeed: const Color(0xFFBB86FC),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const LoginPage(),
    );
  }
}