import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int workMinutes = 25; // default work timer
  int breakMinutes = 5; // default break timer
  int remainingSeconds = 0;
  bool isRunning = false;
  bool isWorkTime = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    remainingSeconds = workMinutes * 60;
  }

  void startTimer() {
    if (timer != null) timer!.cancel();

    setState(() => isRunning = true);

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 0) {
        setState(() => remainingSeconds--);
      } else {
        t.cancel();
        setState(() => isRunning = false);

        if (isWorkTime) {
          NotificationService.showTimerCompletedNotification(
            "Work Session Complete ⏰",
            "Great job! Time for a break 🎉",
          );
          setState(() {
            isWorkTime = false;
            remainingSeconds = breakMinutes * 60;
          });
        } else {
          NotificationService.showTimerCompletedNotification(
            "Break Over 🍵",
            "Let’s get back to work 💪",
          );
          setState(() {
            isWorkTime = true;
            remainingSeconds = workMinutes * 60;
          });
        }
      }
    });
  }

  void pauseTimer() {
    if (timer != null) timer!.cancel();
    setState(() => isRunning = false);
  }

  void resetTimer() {
    if (timer != null) timer!.cancel();
    setState(() {
      isRunning = false;
      isWorkTime = true;
      remainingSeconds = workMinutes * 60;
    });
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    double progress = (isWorkTime
        ? remainingSeconds / (workMinutes * 60)
        : remainingSeconds / (breakMinutes * 60));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pomodoro Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isWorkTime ? "Work Time 💼" : "Break Time ☕",
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Big Circle Timer
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 15,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation(
                        isWorkTime ? Colors.red : Colors.green),
                  ),
                ),
                Text(
                  formatTime(remainingSeconds),
                  style: const TextStyle(
                      fontSize: 40, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Timer Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: isRunning ? pauseTimer : startTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(isRunning ? "Pause" : "Start"),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: resetTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text("Restart"),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // Work / Break Time Settings
            Column(
              children: [
                Text("Work Duration: $workMinutes min",
                    style: const TextStyle(fontSize: 18)),
                Slider(
                  value: workMinutes.toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 11,
                  label: "$workMinutes min",
                  onChanged: (val) {
                    setState(() {
                      workMinutes = val.toInt();
                      if (isWorkTime) remainingSeconds = workMinutes * 60;
                    });
                  },
                ),
                const SizedBox(height: 10),
                Text("Break Duration: $breakMinutes min",
                    style: const TextStyle(fontSize: 18)),
                Slider(
                  value: breakMinutes.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  label: "$breakMinutes min",
                  onChanged: (val) {
                    setState(() {
                      breakMinutes = val.toInt();
                      if (!isWorkTime) remainingSeconds = breakMinutes * 60;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
