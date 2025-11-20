import 'dart:async';
import 'package:flutter/material.dart';
import 'package:device_calendar/device_calendar.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

import '../services/notification_service.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int defaultWorkTime = 25; // minutes
  static const int defaultBreakTime = 5; // minutes

  int workMinutes = defaultWorkTime;
  int breakMinutes = defaultBreakTime;

  late int remainingTime;
  bool isRunning = false;
  bool isWork = true;
  Timer? timer;

  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();

  @override
  void initState() {
    super.initState();
    tz_data.initializeTimeZones();
    remainingTime = workMinutes * 60;
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    timer = Timer.periodic(oneSec, (Timer t) {
      if (remainingTime <= 0) {
        t.cancel();
        setState(() {
          isRunning = false;
          isWork = !isWork;
          remainingTime = (isWork ? workMinutes : breakMinutes) * 60;
        });

        // 🔔 Show notification
        NotificationService.showTimerCompletedNotification();

        // 📅 Save session to calendar
        _addEventToCalendar();
      } else {
        setState(() {
          remainingTime--;
        });
      }
    });

    setState(() {
      isRunning = true;
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingTime = workMinutes * 60;
      isRunning = false;
      isWork = true;
    });
  }

  Future<void> _addEventToCalendar() async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      if (!(permissionsGranted.isSuccess && permissionsGranted.data == true)) {
        return;
      }

      var calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      var calendars = calendarsResult.data;
      if (calendars == null || calendars.isEmpty) return;

      var calendar = calendars.first;

      final now = DateTime.now();
      final startTime = tz.TZDateTime.from(now, tz.local);
      final endTime = tz.TZDateTime.from(
          now.add(Duration(minutes: isWork ? workMinutes : breakMinutes)),
          tz.local);

      final event = Event(
        calendar.id,
        title: isWork ? "Pomodoro Work Session" : "Pomodoro Break",
        start: startTime,
        end: endTime,
      );

      await _deviceCalendarPlugin.createOrUpdateEvent(event);
    } catch (e) {
      debugPrint("Error adding event to calendar: $e");
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int minutes = remainingTime ~/ 60;
    int seconds = remainingTime % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pomodoro Timer"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isWork ? "Work Time" : "Break Time",
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              "$minutes:${seconds.toString().padLeft(2, '0')}",
              style: const TextStyle(fontSize: 48),
            ),
            const SizedBox(height: 40),

            // Editable work/break time input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: "Work (min)"),
                      onChanged: (val) {
                        setState(() {
                          workMinutes = int.tryParse(val) ?? defaultWorkTime;
                          if (isWork) remainingTime = workMinutes * 60;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: "Break (min)"),
                      onChanged: (val) {
                        setState(() {
                          breakMinutes = int.tryParse(val) ?? defaultBreakTime;
                          if (!isWork) remainingTime = breakMinutes * 60;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Control buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isRunning ? pauseTimer : startTimer,
                  child: Text(isRunning ? "Pause" : "Start"),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: resetTimer,
                  child: const Text("Reset"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
