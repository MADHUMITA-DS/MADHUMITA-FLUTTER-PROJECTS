import 'package:flutter/material.dart';

class HealthFactsScreen extends StatelessWidget {
  const HealthFactsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final facts = [
      'Regular breathing exercises can reduce stress and lower blood pressure.',
      'Consistent yoga practice improves flexibility and balance.',
      'Hydration and balanced nutrition support recovery and energy.',
    ];

    final cardColors = [
      Colors.lightBlueAccent,
      Colors.purpleAccent,
      Colors.greenAccent,
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Health Facts',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(height: 8),
        ...List.generate(facts.length, (index) {
          return Card(
            color:
                cardColors[index % cardColors.length], // cycle through colors
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                facts[index],
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          );
        }),
      ],
    );
  }
}
