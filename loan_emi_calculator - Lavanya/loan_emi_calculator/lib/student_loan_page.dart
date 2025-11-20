import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'loan_service.dart';

class StudentLoanPage extends StatefulWidget {
  const StudentLoanPage({super.key});

  @override
  State<StudentLoanPage> createState() => _StudentLoanPageState();
}

class _StudentLoanPageState extends State<StudentLoanPage> {
  final TextEditingController _loanAmountController = TextEditingController();
  final TextEditingController _interestRateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  double? _emi;
  double? _totalPayment;
  double? _totalInterest;

  final LoanService loanService = LoanService(); // Backend service for emulator

  // ------------------- Backend EMI calculation -------------------
  void _calculateEMI() async {
    double principal = double.tryParse(_loanAmountController.text) ?? 0;
    double rate = double.tryParse(_interestRateController.text) ?? 0;
    int tenure = int.tryParse(_tenureController.text) ?? 0;

    if (principal <= 0 || rate <= 0 || tenure <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    double? emi = await loanService.calculateEMI(principal, rate, tenure);

    if (emi != null) {
      setState(() {
        _emi = emi;
        _totalPayment = emi * tenure;
        _totalInterest = (_totalPayment ?? 0) - principal;
      });

      // Optional: save loan details in backend
      bool saved = await loanService.saveLoanDetails({
        'principal': principal,
        'rate': rate,
        'tenure': tenure,
        'emi': emi,
      });
      print('Saved: $saved');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to calculate EMI from backend')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    final bgGradientColors = themeProvider.isDarkMode
        ? [Colors.grey[900]!, Colors.grey[850]!]
        : [Colors.deepPurple.shade100, Colors.deepPurple.shade300];

    final cardColor = themeProvider.isDarkMode ? Colors.grey[850] : Colors.white;
    final titleColor = themeProvider.isDarkMode ? Colors.white : Colors.deepPurple[900]!;
    final iconColor = themeProvider.isDarkMode ? Colors.deepPurpleAccent : Colors.deepPurple;
    final textColor = themeProvider.isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Loan EMI Calculator"),
        backgroundColor: themeProvider.isDarkMode ? Colors.grey[900] : Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Card(
                elevation: 6,
                color: cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Icon(Icons.school_outlined, size: 60, color: iconColor),
                      const SizedBox(height: 12),
                      Text(
                        'Enter Student Loan Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _loanAmountController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Loan Amount (₹)",
                          prefixIcon: Icon(Icons.currency_rupee, color: iconColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _interestRateController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Interest Rate (%)",
                          prefixIcon: Icon(Icons.percent, color: iconColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _tenureController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Loan Tenure (months)",
                          prefixIcon: Icon(Icons.schedule, color: iconColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _calculateEMI,
                          icon: const Icon(Icons.calculate, color: Colors.white),
                          label: const Text("Calculate EMI", style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: iconColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_emi != null) ...[
                        Divider(color: iconColor),
                        const SizedBox(height: 8),
                        Text(
                          "Monthly EMI: ₹${_emi!.toStringAsFixed(2)}",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Total Interest: ₹${_totalInterest!.toStringAsFixed(2)}",
                          style: TextStyle(fontSize: 16, color: iconColor),
                        ),
                        Text(
                          "Total Payment: ₹${_totalPayment!.toStringAsFixed(2)}",
                          style: TextStyle(fontSize: 16, color: iconColor),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.arrow_back, color: iconColor),
                          label: Text('Back to Home', style: TextStyle(color: iconColor)),
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: iconColor),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
