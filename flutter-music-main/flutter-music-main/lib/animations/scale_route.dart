// lib/animations/scale_route.dart
import 'package:flutter/material.dart';

class ScaleRoute extends PageRouteBuilder {
  final Widget page;
  ScaleRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scaleAnimation = Tween<double>(begin: 0.8, end: 1.0)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut));
            return ScaleTransition(scale: scaleAnimation, child: child);
          },
        );
}
