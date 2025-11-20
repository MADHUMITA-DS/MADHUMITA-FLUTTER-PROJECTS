import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';
import '../services/auth_service.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String quizId;
  final List<Map<String, dynamic>> questions;

  const QuizScreen({
    Key? key,
    required this.quizId,
    required this.questions,
  }) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  int _currentQuestion = 0;
  Map<int, String> _answers = {};
  bool _isBlocked = false;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadAttemptedData();

    // Animation for options
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadAttemptedData() async {
    final userId = await AuthService.getUsername();
    if (userId == null) return;

    final attempt = await LeaderboardService.getAttempt(widget.quizId, userId);
    if (attempt != null && mounted) {
      setState(() {
        _isBlocked = true;
        final savedAnswers = attempt["answers"] as Map<String, dynamic>;
        savedAnswers.forEach((key, value) {
          _answers[int.parse(key)] = value.toString();
        });
      });
    }
  }

  Future<void> _submitQuiz() async {
    int score = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i]["answer"]) score++;
    }

    final userId = await AuthService.getUsername();
    if (userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: User not logged in")),
      );
      return;
    }

    final previous = await LeaderboardService.getAttempt(widget.quizId, userId);
    if (previous != null) {
      if (!mounted) return;
      _showBlockedPopup();
      return;
    }

    await LeaderboardService.saveScore(
      score,
      widget.quizId,
      userId,
      _answers.map((k, v) => MapEntry(k.toString(), v)),
    );

    await AuthService.markQuizCompleted(widget.quizId);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: score,
          quizId: widget.quizId,
          answers: _answers.map((k, v) => MapEntry(k.toString(), v)),
        ),
      ),
    );
  }

  void _showBlockedPopup() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Already Attempted"),
        content:
            const Text("You have already attempted this quiz. Try another!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_currentQuestion];

    if (_isBlocked) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Quiz"),
          backgroundColor: Colors.deepPurple,
        ),
        body: const Center(
          child: Text(
            "You’ve already attempted this quiz.",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Question ${_currentQuestion + 1}/${widget.questions.length}",
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              question["question"],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...List.generate(
              (question["options"] as List).length,
              (index) {
                final option = question["options"][index];
                final isSelected = _answers[_currentQuestion] == option;

                return ScaleTransition(
                  scale: _scaleAnimation,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _answers[_currentQuestion] = option;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                colors: [Colors.purpleAccent, Colors.deepPurple],
                              )
                            : const LinearGradient(
                                colors: [Colors.white, Colors.white],
                              ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Colors.deepPurple
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            option,
                            style: TextStyle(
                              fontSize: 18,
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentQuestion > 0)
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _currentQuestion--;
                        _controller.forward(from: 0); // Animate previous question
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade400,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Previous"),
                  ),
                ElevatedButton(
                  onPressed: _answers[_currentQuestion] == null
                      ? null
                      : () {
                          if (_currentQuestion == widget.questions.length - 1) {
                            _submitQuiz();
                          } else {
                            setState(() {
                              _currentQuestion++;
                              _controller.forward(from: 0); // Animate next question
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(_currentQuestion == widget.questions.length - 1
                      ? "Submit"
                      : "Next"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
