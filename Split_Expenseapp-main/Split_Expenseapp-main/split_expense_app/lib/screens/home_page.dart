import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'settings_sheet.dart';
import 'transactions_page.dart';
import '/screens/login_page.dart'; // Make sure this path is correct

class HomePage extends StatefulWidget {
  final String username;
  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> _months = const [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];
  String _selectedMonth = "January";

  final TextEditingController _expenseNameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _earningsController = TextEditingController();

  final Map<String, List<Map<String, dynamic>>> _monthlyExpenses = {};
  final Map<String, double> _monthlyEarnings = {};
  final List<Map<String, dynamic>> _allTransactions = [];

  DateTime _selectedDate = DateTime.now();
  final Random _random = Random();
  final List<String> _profileIcons = [
    "👨‍💼", "👩‍💼", "🦸", "🦸‍♀️", "🧙‍♂️", "🧙‍♀️", "👨‍🚀", "👩‍🚀", "🧑‍🎓", "👨‍🍳", 
    "👩‍🍳", "🧑‍🔬", "👨‍🔧", "👩‍🔧", "🧑‍✈️", "👨‍🎨", "👩‍🎨", "🧑‍🏫", "👨‍🏭", "👩‍🏭"
  ];
  late String _userProfileIcon;

  final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _userProfileIcon = _profileIcons[_random.nextInt(_profileIcons.length)];
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SettingsSheet(
        isDarkMode: _isDarkMode,
        onThemeChanged: (isDark) {
          setState(() {
            _isDarkMode = isDark;
          });
        },
        onLogout: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        },
        username: widget.username,
        profileIcon: _userProfileIcon,
      ),
    );
  }

  // Ask if user wants to split with friends
  Future<bool?> _askIfSplitWithFriends(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: _isDarkMode ? Colors.grey.shade900 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.group,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Split Expense?",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Do you want to split this expense with friends?",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      child: Text(
                        "No",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: _isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7E57C2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      child: Text(
                        "Yes",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Get friends to split with
  Future<List<String>?> _getFriendsToSplitWith(BuildContext context) async {
    final friends = <String>[];
    final friendController = TextEditingController();

    return showDialog<List<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            backgroundColor: _isDarkMode ? Colors.grey.shade900 : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Add Friends",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Enter friend names to split with",
                    style: GoogleFonts.poppins(
                      color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: friendController,
                          style: GoogleFonts.poppins(
                            color: _isDarkMode ? Colors.white : Colors.black,
                          ),
                          decoration: InputDecoration(
                            hintText: "Friend's name",
                            hintStyle: GoogleFonts.poppins(
                              color: _isDarkMode ? Colors.grey.shade500 : Colors.grey.shade600,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: _isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white),
                          onPressed: () {
                            final friend = friendController.text.trim();
                            if (friend.isNotEmpty && !friends.contains(friend)) {
                              setDialogState(() {
                                friends.add(friend);
                              });
                              friendController.clear();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (friends.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Friends to split with:",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: _isDarkMode ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: friends.map((friend) => Chip(
                        label: Text(
                          friend,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            color: _isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        deleteIcon: Icon(Icons.close, size: 18, color: _isDarkMode ? Colors.white : Colors.black),
                        onDeleted: () {
                          setDialogState(() {
                            friends.remove(friend);
                          });
                        },
                        backgroundColor: const Color(0xFF7E57C2).withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      )).toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: _isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: friends.isEmpty ? null : () => Navigator.of(context).pop(friends),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7E57C2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Continue",
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  // Ask for split amounts
  Future<Map<String, double>?> _askSplitAmounts(
      BuildContext context, 
      String expenseName, 
      double totalAmount, 
      List<String> friends) async {
    
    Map<String, double> splitAmounts = {};
    Map<String, TextEditingController> controllers = {};
    
    for (var friend in friends) {
      controllers[friend] = TextEditingController();
    }

    return showDialog<Map<String, double>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            backgroundColor: _isDarkMode ? Colors.grey.shade900 : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Split '$expenseName'",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Total Amount: ${currencyFormat.format(totalAmount)}",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Enter amount each friend owes:",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: _isDarkMode ? Colors.white : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...friends.map((friend) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: controllers[friend],
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      style: GoogleFonts.poppins(
                        color: _isDarkMode ? Colors.white : Colors.black,
                      ),
                      decoration: InputDecoration(
                        labelText: "$friend owes",
                        labelStyle: GoogleFonts.poppins(
                          color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                        ),
                        prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: _isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {});
                      },
                    ),
                  )).toList(),
                  const SizedBox(height: 16),
                  _buildSplitSummary(totalAmount, controllers, friends),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                          ),
                          child: Text(
                            "Cancel",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              color: _isDarkMode ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            double totalEntered = 0.0;
                            Map<String, double> result = {};
                            
                            for (var friend in friends) {
                              final amount = double.tryParse(controllers[friend]!.text.trim()) ?? 0.0;
                              if (amount > 0) {
                                result[friend] = amount;
                                totalEntered += amount;
                              }
                            }
                            
                            if (totalEntered <= totalAmount) {
                              Navigator.of(context).pop(result);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Total split amount (${currencyFormat.format(totalEntered)}) cannot exceed expense amount (${currencyFormat.format(totalAmount)})"),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7E57C2),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            "Confirm Split",
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  Widget _buildSplitSummary(double totalAmount, Map<String, TextEditingController> controllers, List<String> friends) {
    double totalEntered = 0.0;
    
    for (var friend in friends) {
      final amount = double.tryParse(controllers[friend]!.text.trim()) ?? 0.0;
      totalEntered += amount;
    }
    
    final remaining = totalAmount - totalEntered;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: remaining < 0 ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: remaining < 0 ? Colors.red.shade200 : Colors.green.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Split Summary",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Entered:",
                style: GoogleFonts.poppins(color: Colors.grey.shade600),
              ),
              Text(
                currencyFormat.format(totalEntered),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: totalEntered > totalAmount ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Remaining:",
                style: GoogleFonts.poppins(color: Colors.grey.shade600),
              ),
              Text(
                currencyFormat.format(remaining),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: remaining < 0 ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
          if (remaining < 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red.shade400, size: 16),
                const SizedBox(width: 4),
                Text(
                  "Total split exceeds expense amount!",
                  style: GoogleFonts.poppins(
                    color: Colors.red.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _addExpense() async {
    final name = _expenseNameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    
    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please enter valid expense name and amount"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Ask if user wants to split with friends
    final splitWithFriends = await _askIfSplitWithFriends(context);
    if (splitWithFriends == null) return; // User cancelled

    List<String> splitWith = [];
    Map<String, double> splitAmounts = {};

    if (splitWithFriends) {
      // Get friends to split with
      final friendsResult = await _getFriendsToSplitWith(context);
      if (friendsResult == null) return; // User cancelled
      
      splitWith = friendsResult;

      if (splitWith.isNotEmpty) {
        // Ask for split amounts for this specific expense
        final amountsResult = await _askSplitAmounts(context, name, amount, splitWith);
        if (amountsResult == null) return; // User cancelled
        splitAmounts = amountsResult;
      }
    }

    final expense = {
      'name': name,
      'amount': amount,
      'date': _selectedDate,
      'splitBetween': splitWith,
      'splitAmounts': splitAmounts,
      'paidFriends': <String>{},
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
    };

    setState(() {
      _monthlyExpenses.putIfAbsent(_selectedMonth, () => []);
      _monthlyExpenses[_selectedMonth]!.add(expense);
      _allTransactions.add(expense);
    });

    // Clear input fields
    _expenseNameController.clear();
    _amountController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Expense added successfully!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _editExpense(Map<String, dynamic> expense, Function onUpdate) async {
    final nameController = TextEditingController(text: expense['name']);
    final amountController = TextEditingController(text: expense['amount'].toString());
    
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: _isDarkMode ? Colors.grey.shade900 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Edit Expense",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                style: GoogleFonts.poppins(
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: "Expense Name",
                  labelStyle: GoogleFonts.poppins(
                    color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: _isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: GoogleFonts.poppins(
                  color: _isDarkMode ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  labelText: "Amount",
                  labelStyle: GoogleFonts.poppins(
                    color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.currency_rupee),
                  filled: true,
                  fillColor: _isDarkMode ? Colors.grey.shade800 : Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          color: _isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final name = nameController.text.trim();
                        final amount = double.tryParse(amountController.text.trim());
                        if (name.isNotEmpty && amount != null && amount > 0) {
                          Navigator.of(context).pop({
                            'name': name,
                            'amount': amount,
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7E57C2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Save",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (result != null) {
      setState(() {
        // Find and update the expense in allTransactions
        final transactionIndex = _allTransactions.indexWhere((tx) => tx['id'] == expense['id']);
        if (transactionIndex != -1) {
          _allTransactions[transactionIndex]['name'] = result['name'];
          _allTransactions[transactionIndex]['amount'] = result['amount'];
        }
        
        // Update in monthly expenses
        for (var month in _monthlyExpenses.keys) {
          final monthIndex = _monthlyExpenses[month]!.indexWhere((tx) => tx['id'] == expense['id']);
          if (monthIndex != -1) {
            _monthlyExpenses[month]![monthIndex]['name'] = result['name'];
            _monthlyExpenses[month]![monthIndex]['amount'] = result['amount'];
          }
        }
      });
      
      // Call the callback to refresh the transactions page
      onUpdate();
    }
  }

  void _deleteExpense(Map<String, dynamic> expense, Function onUpdate) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: _isDarkMode ? Colors.grey.shade900 : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline,
                  size: 40,
                  color: Colors.red.shade400,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Delete Expense?",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Are you sure you want to delete '${expense['name']}'?",
                style: GoogleFonts.poppins(
                  color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontSize: 16,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade300),
                      ),
                      child: Text(
                        "Cancel",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          color: _isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _allTransactions.removeWhere((tx) => tx['id'] == expense['id']);
                          
                          // Remove from monthly expenses
                          for (var month in _monthlyExpenses.keys) {
                            _monthlyExpenses[month]!.removeWhere((tx) => tx['id'] == expense['id']);
                          }
                        });
                        
                        // Call the callback to refresh the transactions page
                        onUpdate();
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "Delete",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setEarnings() {
    final val = double.tryParse(_earningsController.text.trim());
    if (val == null) return;
    setState(() {
      _monthlyEarnings[_selectedMonth] = val;
    });
    _earningsController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Earnings saved for $_selectedMonth!"),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  double _getMonthTotal(String month) {
    return _monthlyExpenses[month]
            ?.fold<double>(0.0, (sum, e) => sum + ((e['amount'] ?? 0.0) as double)) ??
        0.0;
  }

  double _getRemaining(String month) {
    final earn = _monthlyEarnings[month] ?? 0.0;
    final spent = _getMonthTotal(month);
    return earn - spent;
  }

  List<PieChartSectionData> _getMonthData(String month) {
    final data = _monthlyExpenses[month] ?? [];
    final total = _getMonthTotal(month);
    if (data.isEmpty || total == 0) {
      return [];
    }
    return data.asMap().entries.map((entry) {
      final e = entry.value;
      final idx = entry.key;
      final val = (e['amount'] as double);
      return PieChartSectionData(
        title: e['name'],
        value: val,
        color: [
          const Color(0xFF7E57C2),
          const Color(0xFF26A69A),
          const Color(0xFF42A5F5),
          const Color(0xFFFFA726),
          const Color(0xFFEF5350),
          const Color(0xFFAB47BC),
          const Color(0xFF66BB6A),
          const Color(0xFFFFCA28),
        ][idx % 8],
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _summaryRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              )),
          Text(value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: valueColor ?? Colors.white,
              )),
        ],
      ),
    );
  }

  Widget _inputBox(String hint, TextEditingController ctrl, IconData icon,
      {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType:
          isNumber ? TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: GoogleFonts.poppins(
        color: _isDarkMode ? Colors.white : Colors.black,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: _isDarkMode ? Colors.grey.shade800 : Colors.white,
        labelText: hint,
        labelStyle: GoogleFonts.poppins(
          color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF7E57C2)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _getMonthTotal(_selectedMonth);
    final earnings = _monthlyEarnings[_selectedMonth] ?? 0.0;
    final remaining = _getRemaining(_selectedMonth);
    final currentData = _getMonthData(_selectedMonth);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xFF7E57C2),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _userProfileIcon,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hello, ${widget.username} 👋",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Split Expense Tracker",
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          centerTitle: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: Colors.white),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: _showSettings,
            ),
          ],
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TransactionsPage(
                    transactions: _allTransactions,
                    currencyFormat: currencyFormat,
                    onEditExpense: (expense) => _editExpense(expense, () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TransactionsPage(
                              transactions: _allTransactions,
                              currencyFormat: currencyFormat,
                              onEditExpense: (expense) => _editExpense(expense, () {}),
                              onDeleteExpense: (expense) => _deleteExpense(expense, () {}),
                              onMarkAsPaid: (expense, friend) {
                                setState(() {
                                  expense['paidFriends'] ??= <String>{};
                                  (expense['paidFriends'] as Set<String>).add(friend);
                                });
                              },
                              onMarkAsUnpaid: (expense, friend) {
                                setState(() {
                                  expense['paidFriends'] ??= <String>{};
                                  (expense['paidFriends'] as Set<String>).remove(friend);
                                });
                              },
                            ),
                          ),
                        );
                      }
                    }),
                    onDeleteExpense: (expense) => _deleteExpense(expense, () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TransactionsPage(
                              transactions: _allTransactions,
                              currencyFormat: currencyFormat,
                              onEditExpense: (expense) => _editExpense(expense, () {}),
                              onDeleteExpense: (expense) => _deleteExpense(expense, () {}),
                              onMarkAsPaid: (expense, friend) {
                                setState(() {
                                  expense['paidFriends'] ??= <String>{};
                                  (expense['paidFriends'] as Set<String>).add(friend);
                                });
                              },
                              onMarkAsUnpaid: (expense, friend) {
                                setState(() {
                                  expense['paidFriends'] ??= <String>{};
                                  (expense['paidFriends'] as Set<String>).remove(friend);
                                });
                              },
                            ),
                          ),
                        );
                      }
                    }),
                    onMarkAsPaid: (expense, friend) {
                      setState(() {
                        expense['paidFriends'] ??= <String>{};
                        (expense['paidFriends'] as Set<String>).add(friend);
                      });
                    },
                    onMarkAsUnpaid: (expense, friend) {
                      setState(() {
                        expense['paidFriends'] ??= <String>{};
                        (expense['paidFriends'] as Set<String>).remove(friend);
                      });
                    },
                  ),
                ),
              );
            },
            icon: const Icon(Icons.list_alt, color: Colors.white),
            label: Text(
              "Transactions",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            backgroundColor: const Color(0xFF7E57C2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            elevation: 8,
          ),
        ),
        body: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _isDarkMode
                    ? [Colors.grey.shade900, Colors.grey.shade800]
                    : [const Color(0xFFf5f7fa), const Color(0xFFc3cfe2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Month Selector
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: DropdownButton<String>(
                      value: _selectedMonth,
                      isExpanded: true,
                      underline: const SizedBox(),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                      ),
                      items: _months
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Row(
                                  children: [
                                    const Icon(Icons.calendar_today, size: 18, color: Color(0xFF7E57C2)),
                                    const SizedBox(width: 8),
                                    Text("$m"),
                                  ],
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          if (val != null) _selectedMonth = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Earnings Input
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _inputBox(
                              "Enter Monthly Earnings", _earningsController, Icons.currency_rupee,
                              isNumber: true),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.check, color: Colors.white),
                            onPressed: _setEarnings,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  // Summary Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7E57C2), Color(0xFF26A69A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.3),
                          blurRadius: 25,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.analytics, color: Colors.white, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              "Monthly Summary",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _summaryRow("Earnings:", currencyFormat.format(earnings)),
                        _summaryRow("Spent:", currencyFormat.format(total)),
                        _summaryRow("Balance:", currencyFormat.format(remaining),
                            remaining < 0 ? Colors.red.shade200 : Colors.green.shade200),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  // Pie Chart
                  if (currentData.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: _isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.pie_chart, color: Color(0xFF7E57C2), size: 24),
                              const SizedBox(width: 8),
                              Text(
                                "Expense Distribution",
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 220,
                            child: PieChart(
                              PieChartData(
                                sections: currentData,
                                centerSpaceRadius: 50,
                                sectionsSpace: 2,
                                borderData: FlBorderData(show: false),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: _isDarkMode ? Colors.grey.shade800 : Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.show_chart,
                            size: 60,
                            color: _isDarkMode ? Colors.grey.shade600 : Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No expenses added yet",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "Add your first expense to see the chart",
                            style: GoogleFonts.poppins(
                              color: _isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 25),
                  
                  // Add Expense Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _isDarkMode ? Colors.grey.shade800 : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.add_circle, color: Color(0xFF7E57C2), size: 24),
                            const SizedBox(width: 8),
                            Text(
                              "Add New Expense",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _inputBox("Expense Name", _expenseNameController,
                            Icons.shopping_cart_outlined),
                        const SizedBox(height: 16),
                        _inputBox("Expense Amount", _amountController,
                            Icons.currency_rupee_outlined,
                            isNumber: true),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _isDarkMode ? Colors.grey.shade700 : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.date_range, color: Color(0xFF7E57C2)),
                            title: Text(
                              "Date",
                              style: GoogleFonts.poppins(
                                color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                              ),
                            ),
                            subtitle: Text(
                              DateFormat('dd MMM yyyy').format(_selectedDate),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                                color: _isDarkMode ? Colors.white : Colors.grey.shade800,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.edit, color: Color(0xFF7E57C2)),
                              onPressed: () async {
                                DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime(2022),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) {
                                  setState(() => _selectedDate = picked);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _addExpense,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7E57C2),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                              elevation: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.add_circle_outline, size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  "Add Expense",
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


