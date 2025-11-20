import 'package:flutter/material.dart';
import 'exercises_screen.dart';
import 'reminder_screen.dart';
import 'profile_screen.dart';
import 'routine_builder_screen.dart';
import 'diet_builder_screen.dart'; // Updated import to match file name
import 'quotes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  late final pages = <Widget>[
    const ExercisesScreen(key: ValueKey('ExercisesScreen')),
    const RoutineBuilderScreen(key: ValueKey('RoutineBuilderScreen')),
    const ReminderScreen(key: ValueKey('ReminderScreen')),
    const DietBuilderScreen(key: ValueKey('DietBuilderScreen')),
    const QuotesScreen(key: ValueKey('QuotesScreen')),
    const ProfileScreen(key: ValueKey('ProfileScreen')),
  ];

  final labels = [
    'Exercises',
    'Routine',
    'Reminders',
    'Diet',
    'Quotes',
    'Profile',
  ];

  final List<IconData> icons = [
    Icons.fitness_center,
    Icons.calendar_today,
    Icons.alarm,
    Icons.restaurant_menu,
    Icons.format_quote,
    Icons.person,
  ];

  final List<Color> pageColors = [
    Colors.deepPurple,
    Colors.orange,
    Colors.blue,
    Colors.green,
    Colors.pink,
    Colors.teal,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          elevation: 4,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  pageColors[_index].withOpacity(0.8),
                  pageColors[_index],
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: const Text(
            'PeacePulse',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          centerTitle: true,
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: pages[_index],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        currentIndex: _index,
        selectedItemColor: pageColors[_index],
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (i) => setState(() => _index = i),
        items: [
          for (int i = 0; i < labels.length; i++)
            BottomNavigationBarItem(
              icon: Icon(icons[i]),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}
