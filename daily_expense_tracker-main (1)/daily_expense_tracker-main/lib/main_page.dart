import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'add_transaction_screen.dart';
import 'reports_screen.dart';
import 'budget_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _tabAnimationController;

  @override
  void initState() {
    super.initState();
    _tabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _tabAnimationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _tabAnimationController.forward(from: 0.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Colors.amber.shade400; // Soft gold accent
    final unselectedColor = Colors.grey.shade600;

    final List<Widget> screens = [
      const DashboardScreen(),
      AddTransactionScreen(
        onTransactionAdded: () {
          setState(() {
            _selectedIndex = 0; // Auto-return to Dashboard
          });
        },
      ),
      const ReportsScreen(),
      const BudgetScreen(),
    ];

    return Scaffold(
      body: FadeTransition(
        opacity: _tabAnimationController.drive(
          Tween<double>(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: Curves.easeInOut)),
        ),
        child: screens[_selectedIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: accentColor,
        unselectedItemColor: unselectedColor,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle), label: "Add"),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Reports",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: "Budgets",
          ),
        ],
      ),
    );
  }
}
