import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'dart:async';
import 'package:flutter/services.dart' show rootBundle;

class ExerciseDetailScreen extends StatefulWidget {
  final String title;
  final String desc;
  final Color? color; // optional color from the card

  const ExerciseDetailScreen({
    super.key,
    required this.title,
    required this.desc,
    this.color,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  String? _lottieAsset;
  bool _hasLottie = false;

  @override
  void initState() {
    super.initState();
    _checkLottie();
  }

  Future<void> _checkLottie() async {
    final path =
        'assets/animations/${widget.title.toLowerCase().replaceAll(' ', '_')}.json';
    try {
      final data = await rootBundle.loadString(path);
      if (data.isNotEmpty) {
        setState(() {
          _lottieAsset = path;
          _hasLottie = true;
        });
      }
    } catch (e) {
      setState(() {
        _hasLottie = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        widget.color ?? Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: bgColor,
      ),
      body: Container(
        color: bgColor.withOpacity(0.1), // light tint of card color
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_hasLottie && _lottieAsset != null)
              SizedBox(height: 260, child: Lottie.asset(_lottieAsset!))
            else
              SizedBox(
                height: 260,
                child: Center(child: Text('No animation available')),
              ),
            const SizedBox(height: 12),
            Text(
              widget.desc,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text('Instructions',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                '1. Breathe deeply.\n2. Move slowly.\n3. Hold for several breaths.'),
            const SizedBox(height: 10),
            const Text('Benefits',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
                'Reduces stress, improves flexibility, supports body-mind connection.'),
          ],
        ),
      ),
    );
  }
}
