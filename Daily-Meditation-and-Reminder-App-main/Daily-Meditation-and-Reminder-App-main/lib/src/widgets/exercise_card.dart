import 'package:flutter/material.dart';
import '../screens/exercise_detail_screen.dart';

class ExerciseCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color? color; // new optional color

  const ExerciseCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color ?? Colors.white, // default to white if no color provided
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.self_improvement, size: 36, color: Colors.white),
        title: Text(title, style: TextStyle(color: color != null ? Colors.white : Colors.black)),
        subtitle: Text(subtitle, style: TextStyle(color: color != null ? Colors.white70 : Colors.black54)),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseDetailScreen(
              title: title,
              desc: subtitle,
            ),
          ),
        ),
      ),
    );
  }
}
