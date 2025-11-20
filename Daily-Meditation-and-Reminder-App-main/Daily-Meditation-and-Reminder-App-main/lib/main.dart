import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/services/notification_service.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔔 Request notification permission (Android 13+ & iOS)
  final notifStatus = await Permission.notification.request();
  if (notifStatus.isDenied) {
    debugPrint('⚠️ Notification permission denied.');
  }

  // ⏰ Request exact alarm permission (Android 12+)
  if (await Permission.scheduleExactAlarm.isDenied) {
    await Permission.scheduleExactAlarm.request();
  }

  // Initialize local notifications
  await NotificationService.initialize();

  // Initialize your app-level state
  await App.init();

  runApp(const PeacePulseApp());
}
