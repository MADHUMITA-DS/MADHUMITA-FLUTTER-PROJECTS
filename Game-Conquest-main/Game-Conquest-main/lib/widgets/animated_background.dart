import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';

// Enhanced AnimatedBackground with better performance and visual effects
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final bool enableParticles;
  final bool enableGlow;
  final double intensity;

  const AnimatedBackground({
    super.key, 
    required this.child,
    this.enableParticles = true,
    this.enableGlow = true,
    this.intensity = 1.0,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      duration: Duration(seconds: (20 / widget.intensity).round()),
      vsync: this,
    )..repeat();
    
    _controller2 = AnimationController(
      duration: Duration(seconds: (15 / widget.intensity).round()),
      vsync: this,
    )..repeat();
    
    _controller3 = AnimationController(
      duration: Duration(seconds: (25 / widget.intensity).round()),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Enhanced gradient background with pulse effect
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 2.0 + (_pulseController.value * 0.5),
                  colors: [
                    Color.lerp(
                      const Color(0xFF1E2A47),
                      const Color(0xFF2A3F5F),
                      _pulseController.value * 0.3,
                    )!,
                    const Color(0xFF0A0E1A),
                  ],
                ),
              ),
            );
          },
        ),
        
        // Animated geometric shapes with improved performance
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_controller1, _controller2, _controller3]),
            builder: (context, child) {
              return CustomPaint(
                painter: EnhancedGeometricShapesPainter(
                  animation1: _controller1.value,
                  animation2: _controller2.value,
                  animation3: _controller3.value,
                  enableParticles: widget.enableParticles,
                  enableGlow: widget.enableGlow,
                  intensity: widget.intensity,
                ),
                size: MediaQuery.of(context).size,
              );
            },
          ),
        ),
        
        // Content overlay with subtle backdrop filter
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0.5, sigmaY: 0.5),
          child: Container(
            color: Colors.black.withOpacity(0.1),
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

class EnhancedGeometricShapesPainter extends CustomPainter {
  final double animation1;
  final double animation2;
  final double animation3;
  final bool enableParticles;
  final bool enableGlow;
  final double intensity;

  EnhancedGeometricShapesPainter({
    required this.animation1,
    required this.animation2,
    required this.animation3,
    required this.enableParticles,
    required this.enableGlow,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true;

    // Draw background grid pattern
    _drawBackgroundGrid(canvas, size, paint);
    
    // Draw floating cards with enhanced animation
    _drawEnhancedFloatingCards(canvas, size, paint);
    
    // Draw connecting lines with flow effect
    _drawFlowingLines(canvas, size, paint);
    
    // Draw glowing orbs with particle trails
    if (enableGlow) {
      _drawEnhancedGlowingOrbs(canvas, size, paint);
    }

    // Draw particle system
    if (enableParticles) {
      _drawParticleSystem(canvas, size, paint);
    }

    // Draw neural network connections
    _drawNeuralNetwork(canvas, size, paint);
  }

  void _drawBackgroundGrid(Canvas canvas, Size size, Paint paint) {
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.3;
    paint.color = const Color(0xFF4A90E2).withOpacity(0.1 * intensity);

    final gridSize = 50.0;
    final offsetX = (animation1 * gridSize) % gridSize;
    final offsetY = (animation2 * gridSize) % gridSize;

    // Vertical lines
    for (double x = -offsetX; x < size.width + gridSize; x += gridSize) {
      final opacity = (math.sin(animation3 * 2 * math.pi + x / 100) * 0.5 + 0.5) * 0.3;
      paint.color = const Color(0xFF4A90E2).withOpacity(opacity * intensity);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = -offsetY; y < size.height + gridSize; y += gridSize) {
      final opacity = (math.cos(animation1 * 2 * math.pi + y / 100) * 0.5 + 0.5) * 0.3;
      paint.color = const Color(0xFF4A90E2).withOpacity(opacity * intensity);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawEnhancedFloatingCards(Canvas canvas, Size size, Paint paint) {
    final random = math.Random(42);
    
    for (int i = 0; i < (15 * intensity).round(); i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      
      final x = baseX + (math.sin(animation1 * 2 * math.pi + i) * 50 * intensity);
      final y = baseY + (math.cos(animation2 * 2 * math.pi + i) * 30 * intensity);
      
      final rotationAngle = animation3 * 2 * math.pi * 0.1 + i * 0.5;
      final scale = 0.8 + (math.sin(animation1 * 2 * math.pi + i * 2) * 0.3);
      
      final opacity = (math.sin(animation3 * 2 * math.pi + i) * 0.3 + 0.4)
          .clamp(0.1, 0.7) * intensity;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotationAngle);
      canvas.scale(scale);
      
      // Enhanced card with gradient and glow
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.5;
      paint.color = Color.fromRGBO(74, 144, 226, opacity);
      
      final width = 80 + (i % 3) * 20;
      final height = 50 + (i % 2) * 15;
      final rect = Rect.fromCenter(center: Offset.zero, width: width.toDouble(), height: height.toDouble());
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(12));
      
      // Draw card outline
      canvas.drawRRect(rrect, paint);
      
      // Add inner glow
      if (enableGlow) {
        paint.style = PaintingStyle.fill;
        paint.color = Color.fromRGBO(74, 144, 226, opacity * 0.15);
        canvas.drawRRect(rrect, paint);
        
        // Add corner accents
        paint.color = Color.fromRGBO(80, 200, 120, opacity * 0.8);
        canvas.drawCircle(Offset(-width/2 + 8, -height/2 + 8), 2, paint);
        canvas.drawCircle(Offset(width/2 - 8, height/2 - 8), 2, paint);
      }
      
      canvas.restore();
    }
  }

  void _drawFlowingLines(Canvas canvas, Size size, Paint paint) {
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.0;
    
    for (int i = 0; i < (8 * intensity).round(); i++) {
      final progress = (animation1 + i * 0.1) % 1.0;
      final waveOffset = math.sin(animation2 * 2 * math.pi + i) * 100;
      
      final startX = progress * size.width;
      final startY = (size.height * 0.2) + (i * size.height * 0.1) + waveOffset;
      
      final endX = ((progress + 0.3) % 1.0) * size.width;
      final endY = startY + (math.sin(animation3 * 2 * math.pi + i) * 50);
      
      final opacity = (1.0 - progress) * (math.cos(animation1 * 2 * math.pi + i) * 0.3 + 0.5)
          .clamp(0.1, 0.8) * intensity;
      
      // Create gradient effect along the line
      final gradient = LinearGradient(
        colors: [
          Color.fromRGBO(80, 200, 120, opacity),
          Color.fromRGBO(74, 144, 226, opacity * 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.7, 1.0],
      );
      
      paint.shader = gradient.createShader(Rect.fromPoints(
        Offset(startX, startY),
        Offset(endX, endY),
      ));
      
      // Draw flowing line with curve
      final path = Path();
      path.moveTo(startX, startY);
      path.quadraticBezierTo(
        (startX + endX) / 2 + waveOffset * 0.5,
        (startY + endY) / 2,
        endX,
        endY,
      );
      
      canvas.drawPath(path, paint);
    }
    
    paint.shader = null;
  }

  void _drawEnhancedGlowingOrbs(Canvas canvas, Size size, Paint paint) {
    final random = math.Random(123);
    
    for (int i = 0; i < (10 * intensity).round(); i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      
      final x = baseX + (math.cos(animation2 * 2 * math.pi + i) * 100 * intensity);
      final y = baseY + (math.sin(animation1 * 2 * math.pi + i) * 80 * intensity);
      
      final radius = 15 + (math.sin(animation3 * 2 * math.pi + i) * 10);
      final opacity = (math.sin(animation1 * 2 * math.pi + i) * 0.4 + 0.5)
          .clamp(0.1, 0.8) * intensity;
      
      final pulseScale = 1.0 + (math.sin(animation3 * 4 * math.pi + i * 3) * 0.3);
      
      paint.style = PaintingStyle.fill;
      
      // Multi-layer glow effect
      final glowLayers = [
        (radius * 3 * pulseScale, opacity * 0.1),
        (radius * 2 * pulseScale, opacity * 0.2),
        (radius * pulseScale, opacity * 0.6),
        (radius * 0.5, opacity * 0.9),
        (radius * 0.2, 1.0),
      ];
      
      for (final (glowRadius, glowOpacity) in glowLayers) {
        paint.color = Color.fromRGBO(74, 144, 226, glowOpacity);
        canvas.drawCircle(Offset(x, y), glowRadius, paint);
      }
    }
  }

  void _drawParticleSystem(Canvas canvas, Size size, Paint paint) {
    final random = math.Random(456);
    paint.style = PaintingStyle.fill;
    
    for (int i = 0; i < (50 * intensity).round(); i++) {
      final lifeProgress = (animation1 * 2 + i * 0.02) % 1.0;
      final x = random.nextDouble() * size.width;
      final y = size.height * (1.2 - lifeProgress * 1.5);
      
      final opacity = (1.0 - lifeProgress) * 0.8 * intensity;
      final particleSize = 1.0 + random.nextDouble() * 2;
      
      paint.color = Color.fromRGBO(
        150 + (random.nextInt(105)),
        200 + (random.nextInt(55)),
        255,
        opacity,
      );
      
      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }
  }

  void _drawNeuralNetwork(Canvas canvas, Size size, Paint paint) {
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.8;
    
    // Create nodes
    final nodes = <Offset>[];
    final random = math.Random(789);
    
    for (int i = 0; i < (20 * intensity).round(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      nodes.add(Offset(x, y));
    }
    
    // Connect nearby nodes
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final distance = (nodes[i] - nodes[j]).distance;
        final maxDistance = 150 * intensity;
        
        if (distance < maxDistance) {
          final opacity = (1.0 - distance / maxDistance) * 
                         (math.sin(animation1 * 2 * math.pi + i + j) * 0.3 + 0.4) * 
                         intensity * 0.3;
          
          paint.color = Color.fromRGBO(74, 144, 226, opacity);
          canvas.drawLine(nodes[i], nodes[j], paint);
        }
      }
    }
    
    // Draw nodes
    paint.style = PaintingStyle.fill;
    for (int i = 0; i < nodes.length; i++) {
      final pulsePhase = animation2 * 2 * math.pi + i * 0.5;
      final nodeSize = 2 + (math.sin(pulsePhase) * 1);
      final opacity = (math.cos(pulsePhase) * 0.4 + 0.6) * intensity;
      
      paint.color = Color.fromRGBO(80, 200, 120, opacity);
      canvas.drawCircle(nodes[i], nodeSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant EnhancedGeometricShapesPainter oldDelegate) {
    return oldDelegate.animation1 != animation1 ||
           oldDelegate.animation2 != animation2 ||
           oldDelegate.animation3 != animation3 ||
           oldDelegate.enableParticles != enableParticles ||
           oldDelegate.enableGlow != enableGlow ||
           oldDelegate.intensity != intensity;
  }
}