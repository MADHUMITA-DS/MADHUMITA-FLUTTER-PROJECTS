import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Initializes notification settings and timezone
  static Future<void> initialize() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOSInit = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidInit, iOS: iOSInit);

    await _plugin.initialize(settings,
        onDidReceiveNotificationResponse: (details) {
      debugPrint('🔔 Notification tapped: ${details.payload}');
    });

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  }

  /// Request notification and exact alarm permissions
  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    if (Platform.isAndroid && await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
  }

  /// Android notification details with dynamic channel for each sound
  static AndroidNotificationDetails _androidDetails({String? soundRes}) {
    final channelId =
        soundRes != null ? 'channel_$soundRes' : 'channel_default';
    final channelName =
        soundRes != null ? 'Channel $soundRes' : 'PeacePulse Reminders';
    return AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Reminders for meditation or yoga',
      importance: Importance.max,
      priority: Priority.high,
      playSound: soundRes != null,
      sound: soundRes != null
          ? RawResourceAndroidNotificationSound(soundRes)
          : null,
      enableVibration: true,
    );
  }

  /// Schedule a notification
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? soundRes,
    bool repeatDaily = true,
  }) async {
    final details = NotificationDetails(
      android: _androidDetails(soundRes: soundRes),
      iOS: DarwinNotificationDetails(
        sound: soundRes != null ? '$soundRes.aiff' : null,
      ),
    );

    final tzTime = tz.TZDateTime.from(scheduledDate, tz.local);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: repeatDaily ? DateTimeComponents.time : null,
      payload: soundRes ?? '',
    );

    debugPrint(
        "✅ Reminder scheduled at ${tzTime.toLocal()} with sound: $soundRes");
  }

  /// Cancel notifications
  static Future<void> cancel(int id) async => _plugin.cancel(id);
  static Future<void> cancelAll() async => _plugin.cancelAll();
}
