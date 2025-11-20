import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with SingleTickerProviderStateMixin {
  int workMinutes = 25;
  int breakMinutes = 5;

  late int totalSeconds;
  late int remainingSeconds;
  Timer? timer;
  bool isRunning = false;
  bool isWorkMode = true;

  late AnimationController _rotationController;
  final TextEditingController _workController =
      TextEditingController(text: "25");
  final TextEditingController _breakController =
      TextEditingController(text: "5");

  @override
  void initState() {
    super.initState();
    totalSeconds = workMinutes * 60;
    remainingSeconds = totalSeconds;

    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10));
  }

  @override
  void dispose() {
    timer?.cancel();
    _rotationController.dispose();
    _workController.dispose();
    _breakController.dispose();
    super.dispose();
  }

  void startTimer() {
    if (remainingSeconds <= 0) {
      remainingSeconds = isWorkMode ? workMinutes * 60 : breakMinutes * 60;
      totalSeconds = remainingSeconds;
    }

    if (timer != null && timer!.isActive) return;

    _rotationController.repeat();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          t.cancel();
          isRunning = false;
          _rotationController.stop();

          if (isWorkMode) {
            NotificationService.showNotification(
                "Work Complete", "Time for a break!");
            isWorkMode = false;
            totalSeconds = breakMinutes * 60;
            remainingSeconds = totalSeconds;
          } else {
            NotificationService.showNotification("Break Over", "Back to work!");
            isWorkMode = true;
            totalSeconds = workMinutes * 60;
            remainingSeconds = totalSeconds;
          }
        }
      });
    });

    setState(() {
      isRunning = true;
      totalSeconds = isWorkMode ? workMinutes * 60 : breakMinutes * 60;
    });
  }

  void pauseTimer() {
    timer?.cancel();
    _rotationController.stop();
    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();
    _rotationController.stop();
    setState(() {
      totalSeconds = isWorkMode ? workMinutes * 60 : breakMinutes * 60;
      remainingSeconds = totalSeconds;
      isRunning = false;
    });
  }

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  void updateTimers() {
    setState(() {
      workMinutes = int.tryParse(_workController.text) ?? 25;
      breakMinutes = int.tryParse(_breakController.text) ?? 5;
      totalSeconds = isWorkMode ? workMinutes * 60 : breakMinutes * 60;
      remainingSeconds = totalSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double progress =
        (totalSeconds > 0) ? (remainingSeconds / totalSeconds) : 0.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3E2F5B), Color(0xFF2B5876), Color(0xFF4E4376)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🔥 Animated Heading
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 600),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: Offset(2, 2),
                          blurRadius: 6,
                          color: Colors.black54,
                        ),
                      ],
                    ),
                    child: const Text("Pomodoro Timer"),
                  ),

                  const SizedBox(height: 30),

                  // Outer rotating circle
                  SizedBox(
                    width: 320,
                    height: 320,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        RotationTransition(
                          turns: _rotationController,
                          child: SizedBox(
                            width: 300,
                            height: 300,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 8,
                              backgroundColor: Colors.white12,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isWorkMode
                                    ? Colors.deepPurpleAccent
                                    : Colors.tealAccent,
                              ),
                            ),
                          ),
                        ),
                        // Timer text inside (does not rotate)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatTime(remainingSeconds),
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w300,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isWorkMode ? "Focus" : "Break",
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Editable timer inputs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildTimeInput("Work (min)", _workController),
                      const SizedBox(width: 16),
                      _buildTimeInput("Break (min)", _breakController),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: updateTimers,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Update Timers"),
                  ),

                  const SizedBox(height: 30),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: isRunning ? pauseTimer : startTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isRunning ? Colors.redAccent : Colors.greenAccent,
                          foregroundColor: Colors.black,
                        ),
                        child: Text(isRunning ? "Pause" : "Start"),
                      ),
                      const SizedBox(width: 14),
                      ElevatedButton(
                        onPressed: resetTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade800,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Reset"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // helper widget for input
  Widget _buildTimeInput(String label, TextEditingController controller) {
    return SizedBox(
      width: 100,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white38),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
