// screens/dashboard_screen.dart
// ignore_for_file: unused_import, avoid_print, prefer_typing_uninitialized_variables, non_constant_identifier_names, sort_child_properties_last

import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'subscription_list_screen.dart';
import 'add_subscription_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';
import '../services/reminder_service.dart'; // ADD THIS IMPORT

class DashboardScreen extends StatefulWidget {
  final String name;
  final String email;
  final int userId;
  final Function(ThemeMode) onThemeChanged;
  final ThemeMode themeMode;
  final VoidCallback onLogout;

  const DashboardScreen({
    Key? key,
    required this.name,
    required this.email,
    required this.userId,
    required this.onThemeChanged,
    required this.themeMode,
    required this.onLogout,
  }) : super(key: key);

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    print('=== DASHBOARD INITIALIZED ===');
    print('User: ${widget.name}, Email: ${widget.email}, ID: ${widget.userId}');
    
    _pages = [
      HomeScreen(
        userName: widget.name,
        userId: widget.userId,
        name: widget.name,
      ),
      SubscriptionListScreen(
        userId: widget.userId,
      ),
      AddSubscriptionScreen(
        userId: widget.userId,
      ),
      AnalyticsScreen(
        userId: widget.userId,
      ),
      ProfileScreen(
        onThemeChanged: widget.onThemeChanged,
        themeMode: widget.themeMode,
        name: widget.name,
        email: widget.email,
        userId: widget.userId,
        onLogout: widget.onLogout,
      ),
    ];
    
    print('Dashboard pages initialized with ${_pages.length} screens');
    
    // ADD REMINDER CHECK WHEN DASHBOARD LOADS
    _checkRemindersOnStart();
  }

  // ADD THIS METHOD: Check reminders when dashboard loads
  // In your dashboard_screen.dart, update the _checkRemindersOnStart method:

// ADD THIS METHOD: Check reminders when dashboard loads
void _checkRemindersOnStart() {
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    print('🔔 Checking for subscription reminders...');
    await ReminderService.checkAndSendReminders(context);
  });
}

  void _onItemTapped(int index) {
    print('Navigating to index: $index');
    
    // ADD REMINDER CHECK WHEN NAVIGATING TO SUBSCRIPTIONS TAB
    if (index == 1) { // Subscriptions tab
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        var ReminderService;
        await ReminderService.checkAndSendReminders(context);
      });
    }
    
    setState(() {
      _selectedIndex = index;
    });
  }

  // ADD THIS METHOD: Manual reminder check
  void _manualReminderCheck() {
    print('🔄 Manual reminder check requested');
    var ReminderService;
    ReminderService.manualReminderCheck(context);
  }

  @override
  Widget build(BuildContext context) {
    print('=== DASHBOARD SCREEN BUILDING ===');
    print('Name: ${widget.name}');
    print('Email: ${widget.email}');
    print('UserId: ${widget.userId}');
    print('Current Index: $_selectedIndex');
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.subscriptions_outlined),
              activeIcon: Icon(Icons.subscriptions),
              label: 'Subscriptions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle),
              label: 'Add',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue.shade700,
          unselectedItemColor: Colors.grey.shade600,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        ),
      ),
      // ADD FLOATING ACTION BUTTON FOR REMINDERS
      floatingActionButton: _selectedIndex == 1 ? _buildReminderFAB() : null,
    );
  }

  // ADD THIS WIDGET: Floating Action Button for reminders
  Widget _buildReminderFAB() {
    return FloatingActionButton(
      onPressed: _manualReminderCheck,
      backgroundColor: Colors.orange,
      foregroundColor: Colors.white,
      child: const Icon(Icons.notifications_active),
      tooltip: 'Check for expiring subscriptions',
    );
  }
}