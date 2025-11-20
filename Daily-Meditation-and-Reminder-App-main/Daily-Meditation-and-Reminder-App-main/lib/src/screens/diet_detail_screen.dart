import 'package:flutter/material.dart';

class DietDetailScreen extends StatelessWidget {
  final Map<String, dynamic> diet;

  const DietDetailScreen({super.key, required this.diet});

  @override
  Widget build(BuildContext context) {
    final foods = diet['foods'] ??
        [
          {'meal': 'Breakfast', 'items': 'Oatmeal with berries and almonds'},
          {'meal': 'Lunch', 'items': 'Grilled chicken with quinoa and veggies'},
          {'meal': 'Snack', 'items': 'Greek yogurt with honey'},
          {'meal': 'Dinner', 'items': 'Salmon with steamed broccoli and rice'},
        ];

    final tips = diet['tips'] ??
        [
          'Drink at least 2 liters of water daily.',
          'Avoid processed and fried foods.',
          'Include fiber-rich vegetables in every meal.',
          'Maintain balanced calorie intake for your activity level.',
        ];

    return Scaffold(
      appBar: AppBar(
        title: Text(diet['name'] ?? 'Diet Details'),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Meals in this Diet:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 10),
          ...foods.map((meal) => Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading:
                      const Icon(Icons.restaurant_menu, color: Colors.green),
                  title: Text(
                    meal['meal']!,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(meal['items']!),
                ),
              )),
          const SizedBox(height: 24),
          const Text(
            "Dietary Tips:",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 10),
          ...tips.map((tip) => ListTile(
                leading:
                    const Icon(Icons.local_florist, color: Colors.lightGreen),
                title: Text(tip),
              )),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${diet['name'] ?? 'Diet'} Selected Successfully!',
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            icon: const Icon(Icons.check_circle),
            label: const Text("Select this Diet"),
          ),
        ],
      ),
    );
  }
}
