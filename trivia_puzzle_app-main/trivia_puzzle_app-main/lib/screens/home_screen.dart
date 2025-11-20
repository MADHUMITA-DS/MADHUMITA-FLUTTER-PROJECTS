import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import 'subject_selection_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _showWelcomeText = false;

  @override
  void initState() {
    super.initState();
    _rotationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _onLogoTap() {
    setState(() {
      _showWelcomeText = true;
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showWelcomeText = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trivia Puzzle'),
        actions: [
          IconButton(
            icon: CircleAvatar(
              radius: 20,
              backgroundImage: AssetImage(
                "assets/avatars/avatar_${profile.avatarIndex}.png",
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // ✨ Changed background to light pink
          Container(color: Colors.pink[100]),

          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                ],
              ),
            ),
          ),

          // Animated bubbles
          const BackgroundAnimation(),

          // Main UI content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: _onLogoTap,
                  child: RotationTransition(
                    turns:
                        Tween(begin: 0.0, end: 1.0).animate(_rotationController),
                    child: Image.asset(
                      'assets/logo.png',
                      width: 120,
                      height: 120,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedOpacity(
                  opacity: _showWelcomeText ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Text(
                    'Welcome to Nach Trivia Game',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Select a Subject',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 48),
                _SubjectButton(
                  icon: Icons.calculate,
                  label: 'Math',
                  color: Colors.blue,
                  onTap: () => _navigateToSubject(context, 'Math'),
                ),
                const SizedBox(height: 16),
                _SubjectButton(
                  icon: Icons.science,
                  label: 'Physics',
                  color: Colors.green,
                  onTap: () => _navigateToSubject(context, 'Physics'),
                ),
                const SizedBox(height: 16),
                _SubjectButton(
                  icon: Icons.computer,
                  label: 'Computers',
                  color: Colors.orange,
                  onTap: () => _navigateToSubject(context, 'Computers'),
                ),
                const SizedBox(height: 16), // Spacing for the new button
                _SubjectButton(
                  // ✨ Added Basic GK Button
                  icon: Icons.public,
                  label: 'Basic GK',
                  color: Colors.purple,
                  onTap: () => _navigateToSubject(context, 'Basic GK'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToSubject(BuildContext context, String subject) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectSelectionScreen(subject: subject),
      ),
    );
  }
}

// ------------------ Subject Button ------------------

class _SubjectButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SubjectButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  State<_SubjectButton> createState() => _SubjectButtonState();
}

class _SubjectButtonState extends State<_SubjectButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isHovered = true),
        onTapUp: (_) => setState(() => _isHovered = false),
        onTapCancel: () => setState(() => _isHovered = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: _isHovered ? 300 : 280,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withOpacity(0.2)
                : widget.color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: widget.color, width: 2),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Row(
            children: [
              Icon(widget.icon, size: 40, color: widget.color),
              const SizedBox(width: 16),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------ Background Animation ------------------

class BackgroundAnimation extends StatefulWidget {
  const BackgroundAnimation({super.key});

  @override
  State<BackgroundAnimation> createState() => _BackgroundAnimationState();
}

class _BackgroundAnimationState extends State<BackgroundAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Bubble> _bubbles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    for (int i = 0; i < 30; i++) {
      _bubbles.add(Bubble.random());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: BubblePainter(_bubbles, _controller.value),
          child: Container(),
        );
      },
    );
  }
}

// ------------------ Bubble & Painter ------------------

class Bubble {
  Offset position;
  double radius;
  double speed;
  Color color;

  Bubble({
    required this.position,
    required this.radius,
    required this.speed,
    required this.color,
  });

  factory Bubble.random() {
    final random = Random();
    return Bubble(
      position: Offset(random.nextDouble(), random.nextDouble()),
      radius: random.nextDouble() * 20 + 5,
      speed: random.nextDouble() * 0.25 + 0.1, // ⬅️ Slowed down
      color: Colors.primaries[random.nextInt(Colors.primaries.length)]
          .withOpacity(0.1),
    );
  }

  void update(double progress) {
    position = Offset(position.dx, (position.dy - speed * progress) % 1.2);
  }
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double progress;

  BubblePainter(this.bubbles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    for (final bubble in bubbles) {
      bubble.update(progress);
      paint.color = bubble.color;
      canvas.drawCircle(
        Offset(bubble.position.dx * size.width,
            bubble.position.dy * size.height),
        bubble.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}