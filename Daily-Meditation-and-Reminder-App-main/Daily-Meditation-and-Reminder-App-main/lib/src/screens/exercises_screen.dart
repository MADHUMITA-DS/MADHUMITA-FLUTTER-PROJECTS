import 'package:flutter/material.dart';
import '../widgets/exercise_card.dart';
import '../widgets/meditation_card.dart';
import 'meditation_screen.dart';
import 'exercise_detail_screen.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> exercises = [
      {
        'title': 'Lord of the Dance',
        'desc': 'A graceful balancing pose to open the chest and shoulders.',
        'color': Colors.purpleAccent
      },
      {
        'title': 'Deep Breathing',
        'desc': 'Calming breathwork to center your mind.',
        'color': Colors.lightBlueAccent
      },
      {
        'title': 'Warrior Pose',
        'desc': 'Improve strength and balance.',
        'color': Colors.orangeAccent
      },
      {
        'title': 'Pigeon Pose',
        'desc': 'Improve flexibility and balance.',
        'color': Colors.redAccent
      },
      {
        'title': 'Meditation Mode',
        'desc': 'Relax with peaceful nature sounds and a timer.',
        'color': Colors.tealAccent.shade400,
        'isMeditation': true,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: exercises.length,
      itemBuilder: (ctx, i) {
        final Map<String, dynamic> exercise = exercises[i];
        final String title = exercise['title'] as String;
        final String desc = exercise['desc'] as String;
        final Color color = exercise['color'] as Color;
        final bool isMeditation = exercise['isMeditation'] as bool? ?? false;

        if (isMeditation) {
          return MeditationCard(
            title: title,
            subtitle: desc,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MeditationScreen()),
              );
            },
          );
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ExerciseDetailScreen(
                  title: title,
                  desc: desc,
                  color: color,
                ),
              ),
            );
          },
          child: ExerciseCard(
            title: title,
            subtitle: desc,
            color: color,
          ),
        );
      },
    );
  }
}
