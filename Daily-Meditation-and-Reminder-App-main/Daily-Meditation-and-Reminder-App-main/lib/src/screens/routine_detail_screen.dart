import 'package:flutter/material.dart';

class RoutineDetailScreen extends StatelessWidget {
  final Map<String, dynamic> routine;

  const RoutineDetailScreen({super.key, required this.routine});

  @override
  Widget build(BuildContext context) {
    final exercises = routine['exercises'] ??
        [
          {'title': 'Sun Salutation', 'desc': 'Warm-up and flexibility'},
          {'title': 'Pigeon Pose', 'desc': 'Flexibility and focus'},
          {'title': 'Warrior Pose', 'desc': 'Strength and endurance'},
          {'title': 'Meditation', 'desc': 'Focus and inner peace'},
        ];

    final healthTips = routine['tips'] ??
        [
          'Stay hydrated before and after routine',
          'Maintain proper breathing during poses',
          'Do not overstretch your muscles',
          'Get enough rest and sleep',
        ];

    return Scaffold(
      appBar: AppBar(
        title: Text(routine['name'] ?? 'Routine Details'),
        backgroundColor: Colors.deepPurple,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Exercises in this Routine:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 10),
          ...exercises.map((ex) => Card(
                color: Colors.deepPurple.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.self_improvement,
                      color: Colors.deepPurple),
                  title: Text(
                    ex['title']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(ex['desc']!),
                ),
              )),
          const SizedBox(height: 24),
          const Text(
            "Health Maintenance Tips:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 10),
          ...healthTips.map((tip) => ListTile(
                leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                title: Text(tip),
              )),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Routine Selected Successfully!'),
                  backgroundColor: Colors.deepPurple,
                ),
              );
            },
            icon: const Icon(Icons.check_circle),
            label: const Text("Select this Routine"),
          ),
        ],
      ),
    );
  }
}
