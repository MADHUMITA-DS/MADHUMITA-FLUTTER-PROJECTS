import 'package:flutter/material.dart';
import '../utils/animations.dart';

class SplashScreen extends StatefulWidget {
  final Future<void> Function() onFinish; // ✅ Change to Future<void> Function()

  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      widget.onFinish(); // ✅ This now returns Future<void>
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleAnimation(
              duration: Duration(milliseconds: 1500),
              child: Icon(
                Icons.subscriptions,
                size: 80,
                color: Colors.indigo,
              ),
            ),
            SizedBox(height: 20),
            FadeInAnimation(
              delay: 0.5,
              child: Text(
                "Subscription Manager",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),
            SizedBox(height: 10),
            FadeInAnimation(
              delay: 1.0,
              child: Text(
                "Manage your subscriptions easily",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}