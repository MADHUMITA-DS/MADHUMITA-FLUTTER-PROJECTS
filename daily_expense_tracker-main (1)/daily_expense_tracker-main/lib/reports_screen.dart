import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'db_helper.dart';
import 'transactions_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with TickerProviderStateMixin {
  Map<String, double> categoryTotals = {};
  double totalIncome = 0;
  double totalExpenses = 0;

  String _selectedFilter = "All";

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _tapController;

  @override
  void initState() {
    super.initState();
    _loadReportData();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  Future<void> _loadReportData() async {
    final transactions = await DBHelper.getTransactions();

    Map<String, double> totals = {};
    double income = 0;
    double expenses = 0;
    DateTime now = DateTime.now();

    for (var tx in transactions) {
      double amount = (tx[DBHelper.colAmount] ?? 0).toDouble();
      String type = tx[DBHelper.colType] ?? "";
      String category = tx[DBHelper.colCategory] ?? "Other";

      DateTime? txDate;
      try {
        txDate = DateTime.parse(tx[DBHelper.colDate]);
      } catch (_) {
        continue;
      }

      if (_selectedFilter == "This Week") {
        DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        if (txDate.isBefore(startOfWeek)) continue;
      } else if (_selectedFilter == "This Month") {
        if (txDate.month != now.month || txDate.year != now.year) continue;
      } else if (_selectedFilter == "This Year") {
        if (txDate.year != now.year) continue;
      }

      if (type == "Expense") {
        totals[category] = (totals[category] ?? 0) + amount;
        expenses += amount;
      } else if (type == "Income") {
        income += amount;
      }
    }

    setState(() {
      categoryTotals = totals;
      totalIncome = income;
      totalExpenses = expenses;
    });
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F6FA);
    const cardColor = Colors.white;
    const primaryColor = Color(0xFF1E3A8A);
    const textColor = Color(0xFF111111);
    const incomeColor = Color(0xFF16A34A);
    const expenseColor = Color(0xFFDC2626);

    return Scaffold(
      backgroundColor: bgColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Reports & Analytics",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Montserrat",
                      color: textColor,
                    ),
                  ),
                  DropdownButton<String>(
                    value: _selectedFilter,
                    dropdownColor: cardColor,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: "All", child: Text("All")),
                      DropdownMenuItem(
                        value: "This Week",
                        child: Text("This Week"),
                      ),
                      DropdownMenuItem(
                        value: "This Month",
                        child: Text("This Month"),
                      ),
                      DropdownMenuItem(
                        value: "This Year",
                        child: Text("This Year"),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedFilter = value!;
                      });
                      _loadReportData();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Pie Chart
              const Text(
                "Expenses by Category",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Montserrat",
                  color: textColor,
                ),
              ),
              const SizedBox(height: 20),
              categoryTotals.isEmpty
                  ? const Center(
                      child: Text(
                        "No expense data to display",
                        style: TextStyle(
                          color: Colors.grey,
                          fontFamily: "Montserrat",
                        ),
                      ),
                    )
                  : Container(
                      height: 250,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: PieChart(
                        PieChartData(
                          sections: categoryTotals.entries.map((entry) {
                            return PieChartSectionData(
                              value: entry.value,
                              title:
                                  "${entry.key}\n₹${entry.value.toStringAsFixed(0)}",
                              radius: 60,
                              titleStyle: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Montserrat",
                                color: Colors.black87,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
              const SizedBox(height: 40),

              // Bar Chart
              const Text(
                "Income vs Expenses",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Montserrat",
                  color: textColor,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 250,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    barGroups: [
                      BarChartGroupData(
                        x: 0,
                        barRods: [
                          BarChartRodData(
                            fromY: 0,
                            toY: totalIncome,
                            color: incomeColor,
                            width: 30,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                      BarChartGroupData(
                        x: 1,
                        barRods: [
                          BarChartRodData(
                            fromY: 0,
                            toY: totalExpenses,
                            color: expenseColor,
                            width: 30,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                    ],
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            switch (value.toInt()) {
                              case 0:
                                return const Text(
                                  "Income",
                                  style: TextStyle(color: Colors.black87),
                                );
                              case 1:
                                return const Text(
                                  "Expenses",
                                  style: TextStyle(color: Colors.black87),
                                );
                            }
                            return const Text("");
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Summary Container
              GestureDetector(
                onTapDown: (_) => _tapController.forward(),
                onTapUp: (_) => _tapController.reverse(),
                onTapCancel: () => _tapController.reverse(),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TransactionsScreen(),
                    ),
                  );
                },
                child: AnimatedBuilder(
                  animation: _tapController,
                  builder: (context, child) {
                    double scale = 1 - _tapController.value;
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Income: ₹${totalIncome.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: "Montserrat",
                            color: incomeColor,
                          ),
                        ),
                        Text(
                          "Total Expenses: ₹${totalExpenses.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: "Montserrat",
                            color: expenseColor,
                          ),
                        ),
                        const Divider(color: Colors.grey),
                        Text(
                          "Balance: ₹${(totalIncome - totalExpenses).toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: "Montserrat",
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "👉 Tap to view all transactions",
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            fontFamily: "Montserrat",
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
