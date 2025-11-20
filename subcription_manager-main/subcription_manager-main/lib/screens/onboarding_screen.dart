import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function() onFinished; // ✅ Change to Future<void> Function()

  const OnboardingScreen({super.key, required this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentIndex = 0;

  final List<Map<String, String>> _pages = [
    {
      "title": "Track Subscriptions",
      "subtitle": "Keep track of all your subscriptions in one place",
    },
    {
      "title": "Get Reminders",
      "subtitle": "Never miss a renewal with timely notifications",
    },
    {
      "title": "Save Money",
      "subtitle": "Analyze spending and find cheaper alternatives",
    },
  ];

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      // 👇 Call onFinished which now returns Future<void>
      widget.onFinished();
    }
  }

  void _skip() {
    widget.onFinished(); // 👇 Skip also calls onFinished
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _pages[_currentIndex]["title"]!,
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo),
            ),
            const SizedBox(height: 20),
            Text(
              _pages[_currentIndex]["subtitle"]!,
              style: const TextStyle(fontSize: 18, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  _pages.length,
                  (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentIndex == index ? 20 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? Colors.indigo
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      )),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _nextPage,
              child: Text(
                  _currentIndex == _pages.length - 1 ? "Get Started" : "Next"),
            ),
            TextButton(
              onPressed: _skip,
              child: const Text("Skip"),
            ),
          ],
        ),
      ),
    );
  }
}