import 'package:flutter/material.dart';

import '../utils/dummy_data.dart';
import '../widgets/animated_button.dart';

class DeleteGoalPage extends StatefulWidget {
  const DeleteGoalPage({super.key});

  @override
  State<DeleteGoalPage> createState() => _DeleteGoalPageState();
}

class _DeleteGoalPageState extends State<DeleteGoalPage> with SingleTickerProviderStateMixin {
  int? selectedIndex;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  void deleteGoal() {
    if (selectedIndex != null) {
      dummyGoals.removeAt(selectedIndex!);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Goal Deleted')));
      setState(() {
        selectedIndex = null;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delete Goal', style: TextStyle(fontFamily: 'Roboto')), backgroundColor: const Color(0xFF2575FC)),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                DropdownButton<int>(
                  hint: const Text('Select Goal'),
                  value: selectedIndex,
                  items: List.generate(dummyGoals.length, (index) {
                    return DropdownMenuItem(
                      value: index,
                      child: Text(dummyGoals[index]['title']),
                    );
                  }),
                  onChanged: (value) {
                    setState(() {
                      selectedIndex = value;
                    });
                  },
                ),
                const SizedBox(height: 30),
                AnimatedButton(text: 'Delete Goal', onPressed: deleteGoal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
