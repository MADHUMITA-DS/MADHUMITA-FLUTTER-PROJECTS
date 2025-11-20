import 'package:flutter/material.dart';
import 'db_helper.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> transactions = [];
  String _selectedFilter = "All";

  late AnimationController _tapController;

  @override
  void initState() {
    super.initState();
    _loadTransactions();

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    final allTransactions = await DBHelper.getTransactions();
    DateTime now = DateTime.now();

    List<Map<String, dynamic>> filtered = allTransactions.where((tx) {
      DateTime? txDate;
      try {
        txDate = DateTime.parse(tx[DBHelper.colDate]);
      } catch (_) {
        return false;
      }

      if (_selectedFilter == "This Week") {
        DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return txDate.isAfter(startOfWeek) ||
            txDate.isAtSameMomentAs(startOfWeek);
      } else if (_selectedFilter == "This Month") {
        return txDate.month == now.month && txDate.year == now.year;
      } else if (_selectedFilter == "This Year") {
        return txDate.year == now.year;
      }

      return true;
    }).toList();

    setState(() {
      transactions = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF5F6FA);
    const cardColor = Colors.white;
    const textColor = Color(0xFF111111);
    const accentColor = Color(0xFF1E3A8A);
    const incomeColor = Color(0xFF16A34A);
    const expenseColor = Color(0xFFDC2626);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          "All Transactions",
          style: TextStyle(fontFamily: "Montserrat", color: textColor),
        ),
        actions: [
          DropdownButton<String>(
            dropdownColor: cardColor,
            value: _selectedFilter,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: "All", child: Text("All")),
              DropdownMenuItem(value: "This Week", child: Text("This Week")),
              DropdownMenuItem(value: "This Month", child: Text("This Month")),
              DropdownMenuItem(value: "This Year", child: Text("This Year")),
            ],
            onChanged: (value) {
              setState(() {
                _selectedFilter = value!;
              });
              _loadTransactions();
            },
          ),
        ],
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text(
                "No transactions found",
                style: TextStyle(color: Colors.grey, fontFamily: "Montserrat"),
              ),
            )
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                var tx = transactions[index];
                bool isIncome = tx[DBHelper.colType] == "Income";

                return GestureDetector(
                  onTapDown: (_) => _tapController.forward(),
                  onTapUp: (_) => _tapController.reverse(),
                  onTapCancel: () => _tapController.reverse(),
                  child: AnimatedBuilder(
                    animation: _tapController,
                    builder: (context, child) {
                      double scale = 1 - _tapController.value;
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Card(
                      color: cardColor,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isIncome
                              ? incomeColor
                              : expenseColor,
                          child: Icon(
                            isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          tx[DBHelper.colCategory] ?? "Unknown",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: "Montserrat",
                            color: textColor,
                          ),
                        ),
                        subtitle: Text(
                          tx[DBHelper.colDate] ?? "",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontFamily: "Montserrat",
                          ),
                        ),
                        trailing: Text(
                          "₹${tx[DBHelper.colAmount].toString()}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isIncome ? incomeColor : expenseColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
