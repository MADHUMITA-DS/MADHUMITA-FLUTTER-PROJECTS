import 'package:flutter/material.dart';

import '../utils/dummy_data.dart';
import '../widgets/animated_button.dart';

class AddGoalPage extends StatefulWidget {
  const AddGoalPage({super.key});

  @override
  State<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends State<AddGoalPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();

  void _addGoal() {
    final title = _titleController.text.trim();
    final targetAmount = double.tryParse(_targetController.text.trim()) ?? 0;

    if (title.isEmpty || targetAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid title and target amount')),
      );
      return;
    }

    setState(() {
      dummyGoals.add({
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': 0,
      });
      _titleController.clear();
      _targetController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goal added successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Goal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Goal Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedButton(
              text: 'Add Goal',
              onPressed: _addGoal,
            ),
          ],
        ),
      ),
    );
  }
}
