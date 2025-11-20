import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'loan_service.dart';
import 'car_loan_page.dart';
import 'student_loan_page.dart';
import 'gold_loan_page.dart';
import 'home_loan_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Manual entry controllers
  final TextEditingController _loanAmountController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  // Sliders
  double _interestRate = 10.0;
  double _tenureMonths = 12.0;

  // EMI results
  double? _emi;
  double? _totalPayment;
  double? _totalInterest;

  // Mode switch
  bool _manualMode = false;

  // Backend service
  final LoanService loanService = LoanService(); // emulator
  // final LoanService loanService = LoanService(isPhysicalDevice: true); // physical device

  // ---------------- Manual EMI calculation via backend ----------------
  void _calculateFromManual() async {
    double principal = double.tryParse(_loanAmountController.text) ?? 0;
    double rate = double.tryParse(_rateController.text) ?? 0;
    double months = double.tryParse(_tenureController.text) ?? 0;

    if (principal <= 0 || rate <= 0 || months <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid values')),
      );
      return;
    }

    double? emi = await loanService.calculateEMI(principal, rate, months.toInt());

    if (emi != null) {
      setState(() {
        _emi = emi;
        _totalPayment = emi * months;
        _totalInterest = (_totalPayment ?? 0) - principal;
      });

      // Optional: save loan details in backend
      bool saved = await loanService.saveLoanDetails({
        'principal': principal,
        'rate': rate,
        'tenure': months,
        'emi': emi,
      });
      print('Saved: $saved');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to calculate EMI from backend')),
      );
    }
  }

  // ---------------- Slider EMI calculation via backend ----------------
  void _calculateFromSliders() async {
    double principal = 100000; // Example amount
    double months = _tenureMonths;

    double? emi = await loanService.calculateEMI(principal, _interestRate, months.toInt());

    if (emi != null) {
      setState(() {
        _emi = emi;
        _totalPayment = emi * months;
        _totalInterest = (_totalPayment ?? 0) - principal;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to calculate EMI from backend')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final bgGradient = isDark
        ? [Colors.grey[900]!, Colors.grey[850]!]
        : [Colors.indigo.shade100, Colors.indigo.shade300];
    final cardColor = isDark ? Colors.grey[850] : Colors.white;
    final iconColor = isDark ? Colors.amber : Colors.indigo;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Loan EMI Calculator"),
        backgroundColor: isDark ? Colors.grey[900] : Colors.indigo,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => themeProvider.toggleTheme(),
          ),
          Switch(
            value: _manualMode,
            activeColor: Colors.white,
            onChanged: (val) => setState(() => _manualMode = val),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Card(
                color: cardColor,
                elevation: 8,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Icon(Icons.calculate_outlined, size: 60, color: iconColor),
                      const SizedBox(height: 16),
                      Text(
                        _manualMode
                            ? "Manual EMI Calculator"
                            : "Quick EMI Calculator",
                        style: TextStyle(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ------------------ Manual Mode ------------------
                      if (_manualMode) ...[
                        TextField(
                          controller: _loanAmountController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: "Loan Amount (₹)",
                            prefixIcon: Icon(Icons.currency_rupee, color: iconColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _rateController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: "Interest Rate (%)",
                            prefixIcon: Icon(Icons.percent, color: iconColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _tenureController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: "Tenure (Months)",
                            prefixIcon: Icon(Icons.timer, color: iconColor),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: iconColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _calculateFromManual,
                          child: const Text("Calculate EMI",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ] else ...[
                        Text(
                          "Interest Rate: ${_interestRate.toStringAsFixed(1)}%",
                          style: TextStyle(color: textColor),
                        ),
                        Slider(
                          value: _interestRate,
                          min: 1,
                          max: 20,
                          divisions: 190,
                          onChanged: (val) => setState(() => _interestRate = val),
                          activeColor: iconColor,
                        ),
                        Text(
                          "Tenure: ${_tenureMonths.toStringAsFixed(0)} months",
                          style: TextStyle(color: textColor),
                        ),
                        Slider(
                          value: _tenureMonths,
                          min: 1,
                          max: 360,
                          divisions: 359,
                          onChanged: (val) => setState(() => _tenureMonths = val),
                          activeColor: iconColor,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: iconColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: _calculateFromSliders,
                          child: const Text("Calculate EMI for ₹1,00,000",
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],

                      const SizedBox(height: 24),
                      if (_emi != null && _emi! > 0) ...[
                        Text("EMI: ₹${_emi!.toStringAsFixed(2)}",
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                        Text("Total Interest: ₹${_totalInterest!.toStringAsFixed(2)}",
                            style: TextStyle(color: textColor)),
                        Text("Total Payment: ₹${_totalPayment!.toStringAsFixed(2)}",
                            style: TextStyle(color: textColor)),
                      ],
                      const SizedBox(height: 24),

                      // ------------------ Loan type buttons ------------------
                      Column(
                        children: [
                          _loanButton("Car Loan", Icons.directions_car,
                              const CarLoanPage(), iconColor, textColor),
                          const SizedBox(height: 12),
                          _loanButton("Student Loan", Icons.school_outlined,
                              const StudentLoanPage(), iconColor, textColor),
                          const SizedBox(height: 12),
                          _loanButton("Gold Loan", Icons.monetization_on,
                              const GoldLoanPage(), iconColor, textColor),
                          const SizedBox(height: 12),
                          _loanButton("Home Loan", Icons.home,
                              const HomeLoanPage(), iconColor, textColor),
                        ],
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

  // ------------------ Reusable Loan Buttons ------------------
  Widget _loanButton(String title, IconData icon, Widget page, Color iconColor,
      Color textColor) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(icon, color: iconColor),
        label: Text(title, style: TextStyle(color: textColor)),
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (context) => page)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: iconColor),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}
