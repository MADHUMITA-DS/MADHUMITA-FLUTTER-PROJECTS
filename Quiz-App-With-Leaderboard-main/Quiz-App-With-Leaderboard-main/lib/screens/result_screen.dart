import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import '../services/leaderboard_service.dart';
import '../services/auth_service.dart';
import 'leaderboard_screen.dart';
import '../widgets/custom_button.dart';
import '../data/quiz_data.dart';

class ResultScreen extends StatefulWidget {
  final int score;
  final String quizId;
  final Map<String, String>? answers;

  const ResultScreen({
    super.key,
    required this.score,
    required this.quizId,
    this.answers,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;
  late Animation<Offset> _contentSlide;
  late Animation<Offset> _buttonSlide;

  String _message = "";
  Color _messageColor = Colors.grey;
  bool _shouldPlayConfetti = false;

  @override
  void initState() {
    super.initState();

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _buttonSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    ));

    // Result message logic
    final idx = quizzes.indexWhere((q) => q["id"] == widget.quizId);
    final total = idx != -1 ? (quizzes[idx]["questions"] as List).length : 1;
    final percent = widget.score / max(1, total);

    if (percent >= 0.8) {
      _message = "🌟 Outstanding! You're a quiz master!";
      _messageColor = Colors.greenAccent.shade400;
      _shouldPlayConfetti = true;
    } else if (percent >= 0.5) {
      _message = "🎉 Nice! Keep practicing to get even better!";
      _messageColor = Colors.orangeAccent;
      _shouldPlayConfetti = true;
    } else {
      _message = "💡 Keep going — practice makes progress!";
      _messageColor = Colors.redAccent.shade200;
      _shouldPlayConfetti = false;
    }

    _controller.forward();

    if (_shouldPlayConfetti) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _confettiController.play();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _saveAndViewLeaderboard() async {
    final userId = await AuthService.getUsername();
    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: User not logged in")),
      );
      return;
    }

    await LeaderboardService.saveScore(
      widget.score,
      widget.quizId,
      userId,
      widget.answers,
    );

    await AuthService.markQuizCompleted(widget.quizId);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final cardWidth = min(width * 0.92, 600.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Result"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purpleAccent, Colors.deepPurple, Colors.pinkAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.05,
              numberOfParticles: 10,
              maxBlastForce: 25,
              minBlastForce: 10,
              gravity: 0.25,
              colors: const [
                Colors.purpleAccent,
                Colors.deepPurple,
                Colors.pinkAccent,
                Colors.amber,
                Colors.blueAccent,
              ],
              shouldLoop: false,
              blastDirectionality: BlastDirectionality.explosive,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SlideTransition(
                      position: _contentSlide,
                      child: FadeTransition(
                        opacity: _fade,
                        child: ScaleTransition(
                          scale: _scale,
                          child: Container(
                            width: cardWidth,
                            padding: const EdgeInsets.symmetric(
                                vertical: 28, horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 10,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text(
                                  "Your Score",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "${widget.score}",
                                  style: TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amberAccent.shade200,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 12,
                                        color: Colors.black.withOpacity(0.45),
                                        offset: const Offset(3, 3),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  _message,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _messageColor,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Builder(builder: (context) {
                                  final idx = quizzes.indexWhere(
                                      (q) => q["id"] == widget.quizId);
                                  final total = idx != -1
                                      ? (quizzes[idx]["questions"] as List).length
                                      : 1;
                                  final percent =
                                      ((widget.score / max(1, total)) * 100).round();
                                  return Text(
                                    "$percent% • ${widget.score} / $total",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SlideTransition(
                      position: _buttonSlide,
                      child: SizedBox(
                        width: cardWidth * 0.7,
                        child: CustomButton(
                          text: "Save & View Leaderboard",
                          icon: Icons.save_alt,
                          onPressed: _saveAndViewLeaderboard,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: cardWidth * 0.5,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                        ),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LeaderboardScreen()),
                          );
                        },
                        child: const Text("Skip saving → View leaderboard"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
