import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'diet_detail_screen.dart';

class DietBuilderScreen extends StatelessWidget {
  const DietBuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    final defaultDiets = [
      {
        'name': 'Keto Diet',
        'foods': [
          {'meal': 'Breakfast', 'items': 'Scrambled eggs with avocado'},
          {'meal': 'Lunch', 'items': 'Zucchini noodles with pesto'},
          {'meal': 'Dinner', 'items': 'Grilled salmon with spinach salad'}
        ],
        'tips': [
          'Avoid carbs like bread and pasta.',
          'Focus on healthy fats and proteins.',
          'Stay hydrated with electrolytes.'
        ]
      },
      {
        'name': 'Mediterranean Diet',
        'foods': [
          {'meal': 'Breakfast', 'items': 'Greek yogurt with honey and nuts'},
          {'meal': 'Lunch', 'items': 'Hummus wrap with olive oil salad'},
          {'meal': 'Dinner', 'items': 'Baked fish with couscous'}
        ],
        'tips': [
          'Use olive oil as the main fat source.',
          'Eat plenty of fruits and vegetables.',
          'Limit red meat consumption.'
        ]
      },
      {
        'name': 'High Protein Diet',
        'foods': [
          {'meal': 'Breakfast', 'items': 'Protein shake with banana'},
          {'meal': 'Lunch', 'items': 'Chicken breast and sweet potatoes'},
          {'meal': 'Dinner', 'items': 'Paneer curry with brown rice'}
        ],
        'tips': [
          'Include protein in every meal.',
          'Stay active to utilize muscle energy.',
          'Avoid processed protein sources.'
        ]
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diet Plans'),
        backgroundColor: Colors.green,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: defaultDiets.length,
        itemBuilder: (context, index) {
          final diet = defaultDiets[index];
          final dietName = diet['name'] as String; // Fixed null safety
          return Card(
            color: Colors.green.shade50,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              title: Text(
                dietName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green),
              ),
              subtitle: const Text("Tap to view foods & details"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  color: Colors.greenAccent),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DietDetailScreen(diet: diet),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
