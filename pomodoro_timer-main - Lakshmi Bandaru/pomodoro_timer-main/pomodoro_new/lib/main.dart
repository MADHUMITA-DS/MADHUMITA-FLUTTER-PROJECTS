import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/signup_page.dart';
import 'screens/login_page.dart';
import 'screens/dashboard_page.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await _requestNotificationPermission(); // ✅ Ask runtime permission
  runApp(const MyApp());
}

/// Function to request notification permission (Android 13+)
Future<void> _requestNotificationPermission() async {
  final status = await Permission.notification.status;
  if (!status.isGranted) {
    await Permission.notification.request();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pomodoro App',
      theme: ThemeData.dark(),
      initialRoute: '/signup',
      routes: {
        '/signup': (context) => const SignupPage(),
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}
