import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Bubble> bubbles;
  final Random rnd = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    bubbles = List.generate(40, (_) => _randomBubble());
  }

  _Bubble _randomBubble() {
    return _Bubble(
      x: rnd.nextDouble(),
      y: rnd.nextDouble(),
      radius: 6 + rnd.nextDouble() * 24,
      speed: 0.2 + rnd.nextDouble() * 0.6,
      color: Colors.primaries[rnd.nextInt(Colors.primaries.length)].withOpacity(
        0.18 + rnd.nextDouble() * 0.4,
      ),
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
      animation: _controller,
      builder: (_, __) {
        for (var b in bubbles) {
          b.y -= b.speed * 0.002;
          if (b.y < -0.2) {
            b.y = 1.2;
            b.x = rnd.nextDouble();
            b.radius = 6 + rnd.nextDouble() * 24;
            b.color = Colors.primaries[rnd.nextInt(Colors.primaries.length)]
                .withOpacity(0.18 + rnd.nextDouble() * 0.4);
          }
        }
        return CustomPaint(painter: _BGPainter(bubbles), child: widget.child);
      },
    );
  }
}

class _Bubble {
  double x, y, radius, speed;
  Color color;
  _Bubble({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.color,
  });
}

class _BGPainter extends CustomPainter {
  final List<_Bubble> bubbles;
  _BGPainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0f1b2d), Color(0xFF102336), Color(0xFF071428)],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    for (var b in bubbles) {
      final p = Paint()..color = b.color;
      canvas.drawCircle(
        Offset(b.x * size.width, b.y * size.height),
        b.radius,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
