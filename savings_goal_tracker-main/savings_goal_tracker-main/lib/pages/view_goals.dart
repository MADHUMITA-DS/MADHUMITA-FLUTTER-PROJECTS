import 'package:flutter/material.dart';

import '../utils/dummy_data.dart';
import '../widgets/animated_card.dart';

class ViewGoalsPage extends StatelessWidget {
  const ViewGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('View Goals', style: TextStyle(fontFamily: 'Roboto')), backgroundColor: const Color(0xFF2575FC)),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: dummyGoals.length,
        itemBuilder: (context, index) {
          final goal = dummyGoals[index];
          double progress = goal['savedAmount'] / goal['targetAmount'];
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: AnimatedCard(title: goal['title'], progress: progress),
          );
        },
      ),
    );
  }
}
