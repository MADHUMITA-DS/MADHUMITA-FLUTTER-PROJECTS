import 'package:flutter/material.dart';

class QuotesScreen extends StatelessWidget {
  const QuotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quotes = [
      'Breathe. Let go. And remind yourself that this very moment is the only one you know you have for sure.',
      'The nature of yoga is to shine the light of awareness into the darkest corners of the body.',
      "Take care of your body. It's the only place you have to live.",
    ];

    final cardColors = [
      Colors.purpleAccent.shade100,
      Colors.lightBlueAccent.shade100,
      Colors.orangeAccent.shade100,
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Daily Quotes',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
        const SizedBox(height: 8),
        ...List.generate(quotes.length, (index) {
          return Card(
            color: cardColors[index % cardColors.length],
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                quotes[index],
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          );
        }),
      ],
    );
  }
}
