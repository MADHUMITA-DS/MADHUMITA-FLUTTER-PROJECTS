import 'package:flutter/material.dart';

import '../utils/dummy_data.dart';
import '../widgets/animated_button.dart';
import '../widgets/animated_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();
  final TextEditingController _savedController = TextEditingController();

  int? _selectedIndexForUpdate;
  int? _selectedIndexForDelete;

  void _addGoal() {
    if (_titleController.text.isEmpty || _targetController.text.isEmpty) {
      return;
    }
    setState(() {
      dummyGoals.add({
        'title': _titleController.text,
        'targetAmount': double.tryParse(_targetController.text) ?? 0,
        'savedAmount': 0,
      });
      _titleController.clear();
      _targetController.clear();
    });
  }

  void _updateGoal() {
    if (_selectedIndexForUpdate == null) {
      return;
    }
    setState(() {
      dummyGoals[_selectedIndexForUpdate!] = {
        'title': _titleController.text,
        'targetAmount': double.tryParse(_targetController.text) ?? 0,
        'savedAmount': double.tryParse(_savedController.text) ?? 0,
      };
      _selectedIndexForUpdate = null;
      _titleController.clear();
      _targetController.clear();
      _savedController.clear();
    });
  }

  void _deleteGoal() {
    if (_selectedIndexForDelete == null) {
      return;
    }
    setState(() {
      dummyGoals.removeAt(_selectedIndexForDelete!);
      _selectedIndexForDelete = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Savings Goals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Add Goal Section
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Add Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
                  TextField(controller: _targetController, decoration: const InputDecoration(labelText: 'Target Amount')),
                  const SizedBox(height: 10),
                  AnimatedButton(text: 'Add Goal', onPressed: _addGoal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Update Goal Section
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Update Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  DropdownButton<int>(
                    hint: const Text('Select Goal'),
                    value: _selectedIndexForUpdate,
                    items: List.generate(dummyGoals.length, (index) {
                      return DropdownMenuItem(value: index, child: Text(dummyGoals[index]['title']));
                    }),
                    onChanged: (value) {
                      setState(() {
                        _selectedIndexForUpdate = value;
                        if (value != null) {
                          final goal = dummyGoals[value];
                          _titleController.text = goal['title'];
                          _targetController.text = goal['targetAmount'].toString();
                          _savedController.text = goal['savedAmount'].toString();
                        }
                      });
                    },
                  ),
                  TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
                  TextField(controller: _targetController, decoration: const InputDecoration(labelText: 'Target Amount')),
                  TextField(controller: _savedController, decoration: const InputDecoration(labelText: 'Saved Amount')),
                  const SizedBox(height: 10),
                  AnimatedButton(text: 'Update Goal', onPressed: _updateGoal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Delete Goal Section
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Delete Goal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  DropdownButton<int>(
                    hint: const Text('Select Goal'),
                    value: _selectedIndexForDelete,
                    items: List.generate(dummyGoals.length, (index) {
                      return DropdownMenuItem(value: index, child: Text(dummyGoals[index]['title']));
                    }),
                    onChanged: (value) => setState(() => _selectedIndexForDelete = value),
                  ),
                  const SizedBox(height: 10),
                  AnimatedButton(text: 'Delete Goal', onPressed: _deleteGoal),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Text('Your Goals', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          // Show goals
          Column(
            children: dummyGoals.map((goal) {
              final progress = goal['savedAmount'] / (goal['targetAmount'] == 0 ? 1 : goal['targetAmount']);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AnimatedCard(title: goal['title'], progress: progress),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
