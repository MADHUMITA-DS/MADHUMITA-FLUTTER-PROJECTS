import 'package:flutter/material.dart';

class BrushStyle {
  final Color color;
  final double strokeWidth;
  final bool isGlow;

  BrushStyle({required this.color, this.strokeWidth = 4.0, this.isGlow = false});
}
