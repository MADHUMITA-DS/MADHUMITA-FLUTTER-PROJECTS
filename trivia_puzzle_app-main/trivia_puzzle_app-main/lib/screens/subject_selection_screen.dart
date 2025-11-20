// screens/subject_selection_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/question.dart';
import 'gameplay_screen.dart';

class SubjectSelectionScreen extends StatelessWidget {
  final String subject;

  const SubjectSelectionScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subject),
      ),
      body: Stack(
        children: [
          // This is the new animated background
          const _PuzzleBackground(),

          // This is the original content on top
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Select Game Mode',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                ),
                const SizedBox(height: 48),
                _GlowingButton(
                  icon: Icons.list,
                  label: 'Multiple Choice',
                  color: Colors.purple,
                  onTap: () => _navigateToGame(context, QuestionType.mcq),
                ),
                const SizedBox(height: 16),
                _GlowingButton(
                  icon: Icons.check_circle,
                  label: 'True/False',
                  color: Colors.teal,
                  onTap: () => _navigateToGame(context, QuestionType.trueFalse),
                ),
                const SizedBox(height: 16),
                _GlowingButton(
                  icon: Icons.lightbulb,
                  label: 'Riddles',
                  color: Colors.amber,
                  onTap: () => _navigateToGame(context, QuestionType.riddle),
                ),
                const SizedBox(height: 16),
                _GlowingButton(
                  icon: Icons.shuffle,
                  label: 'Anagrams',
                  color: Colors.red,
                  onTap: () => _navigateToGame(context, QuestionType.anagram),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToGame(BuildContext context, QuestionType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameplayScreen(subject: subject, type: type),
      ),
    );
  }
}

// NEW WIDGET: The main container for the animated background.
class _PuzzleBackground extends StatelessWidget {
  final int numberOfPieces = 25;

  const _PuzzleBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.lightBlue[100],
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: List.generate(
              numberOfPieces,
              (index) => _MovingPiece(
                constraints: constraints,
              ),
            ),
          );
        },
      ),
    );
  }
}

// NEW WIDGET: Represents a single, animating puzzle piece.
class _MovingPiece extends StatefulWidget {
  final BoxConstraints constraints;

  const _MovingPiece({required this.constraints});

  @override
  State<_MovingPiece> createState() => _MovingPieceState();
}

class _MovingPieceState extends State<_MovingPiece>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  late final double _size;
  late final Color _color;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _size = _random.nextDouble() * 50 + 20;
    _color = Colors.white.withOpacity(_random.nextDouble() * 0.4 + 0.1);
    final duration =
        Duration(milliseconds: _random.nextInt(15000) + 5000);

    final startPosition = Offset(
      _random.nextDouble() * widget.constraints.maxWidth,
      _random.nextDouble() * widget.constraints.maxHeight,
    );
    final endPosition = Offset(
      _random.nextDouble() * widget.constraints.maxWidth,
      _random.nextDouble() * widget.constraints.maxHeight,
    );

    _controller = AnimationController(vsync: this, duration: duration)
      ..repeat(reverse: true);

    _animation = Tween<Offset>(begin: startPosition, end: endPosition).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: _animation.value.dx - (_size / 2),
          top: _animation.value.dy - (_size / 2),
          child: child!,
        );
      },
      child: Icon(
        Icons.extension,
        size: _size,
        color: _color,
      ),
    );
  }
}


// Glowing animated button (No changes made here)
class _GlowingButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _GlowingButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<_GlowingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, _) {
            final glow = _isHovered || _isPressed ? _glowAnimation.value : 0.0;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeInOut,
              width: 280,
              padding: const EdgeInsets.all(20),
              transform: Matrix4.identity()
                ..scale(_isPressed ? 0.95 : 1.0),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.color.withOpacity(_isHovered ? 0.9 : 0.6),
                  width: 2,
                ),
                boxShadow: [
                  if (_isHovered || _isPressed)
                    BoxShadow(
                      color: widget.color.withOpacity(0.6),
                      blurRadius: 10 + glow,
                      spreadRadius: 1 + glow / 3,
                      offset: const Offset(0, 0),
                    ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(widget.icon, size: 32, color: widget.color),
                  const SizedBox(width: 16),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.color,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}