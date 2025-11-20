import 'package:flutter/material.dart';

import '../utils/dummy_data.dart';
import '../widgets/animated_button.dart';

class UpdateGoalPage extends StatefulWidget {
  const UpdateGoalPage({super.key});

  @override
  State<UpdateGoalPage> createState() => _UpdateGoalPageState();
}

class _UpdateGoalPageState extends State<UpdateGoalPage> {
  int? _selectedIndex;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _savedController = TextEditingController();

  void _updateGoal() {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a goal to update')),
      );
      return;
    }

    final title = _titleController.text.trim();
    final targetAmount = double.tryParse(_targetController.text.trim()) ?? 0;
    final savedAmount = double.tryParse(_savedController.text.trim()) ?? 0;

    if (title.isEmpty || targetAmount <= 0 || savedAmount < 0 || savedAmount > targetAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    setState(() {
      dummyGoals[_selectedIndex!] = {
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
      };
      _selectedIndex = null;
      _titleController.clear();
      _targetController.clear();
      _savedController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Goal updated successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Update Goal')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButton<int>(
              hint: const Text('Select a Goal'),
              value: _selectedIndex,
              items: List.generate(dummyGoals.length, (index) {
                return DropdownMenuItem(
                  value: index,
                  child: Text(dummyGoals[index]['title']),
                );
              }),
              onChanged: (value) {
                setState(() {
                  _selectedIndex = value;
                  if (value != null) {
                    final goal = dummyGoals[value];
                    _titleController.text = goal['title'];
                    _targetController.text = goal['targetAmount'].toString();
                    _savedController.text = goal['savedAmount'].toString();
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Goal Title', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target Amount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _savedController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Saved Amount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            AnimatedButton(text: 'Update Goal', onPressed: _updateGoal),
          ],
        ),
      ),
    );
  }
}
