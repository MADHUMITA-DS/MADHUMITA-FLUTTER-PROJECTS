import 'package:flutter/material.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen>
    with SingleTickerProviderStateMixin {
  final Map<String, double> budgets = {
    "Food": 5000,
    "Travel": 3000,
    "Shopping": 4000,
    "General": 2000,
    "Bills": 2500,
  };

  final Map<String, double> spent = {
    "Food": 0,
    "Travel": 0,
    "Shopping": 0,
    "General": 0,
    "Bills": 0,
  };

  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _buttonController.dispose();
    super.dispose();
  }

  void _setBudget(String category) {
    final controller = TextEditingController(
      text: budgets[category]!.toStringAsFixed(0),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          "Set Budget for $category",
          style: const TextStyle(
            fontFamily: "Montserrat",
            color: Color(0xFF111111),
          ),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            color: Color(0xFF111111),
            fontFamily: "Montserrat",
          ),
          decoration: const InputDecoration(
            labelText: "Enter budget (₹)",
            labelStyle: TextStyle(color: Colors.grey),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF1E3A8A), width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.grey, fontFamily: "Montserrat"),
            ),
          ),
          GestureDetector(
            onTapDown: (_) => _buttonController.forward(),
            onTapUp: (_) => _buttonController.reverse(),
            onTapCancel: () => _buttonController.reverse(),
            onTap: () {
              setState(() {
                budgets[category] =
                    double.tryParse(controller.text) ?? budgets[category]!;
              });
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Budget Updated!"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: AnimatedBuilder(
              animation: _buttonController,
              builder: (context, child) {
                double scale = 1 - _buttonController.value;
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Save",
                  style: TextStyle(
                    fontFamily: "Montserrat",
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F6FA);
    const cardColor = Colors.white;
    const textColor = Color(0xFF111111);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          "Budgets",
          style: TextStyle(fontFamily: "Montserrat", color: textColor),
        ),
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: budgets.keys.map((category) {
          double budget = budgets[category]!;
          double used = spent[category] ?? 0;
          double percent = (used / budget).clamp(0.0, 1.0);

          Color progressColor;
          if (percent < 0.6) {
            progressColor = const Color(0xFF16A34A);
          } else if (percent < 0.9) {
            progressColor = Colors.orangeAccent;
          } else {
            progressColor = const Color(0xFFDC2626);
          }

          return Card(
            color: cardColor,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        category,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Montserrat",
                          color: textColor,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFF1E3A8A)),
                        onPressed: () => _setBudget(category),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: percent,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation(progressColor),
                    minHeight: 12,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "₹${used.toStringAsFixed(0)} / ₹${budget.toStringAsFixed(0)}",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: "Montserrat",
                      color: progressColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
