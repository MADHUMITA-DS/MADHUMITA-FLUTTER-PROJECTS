import 'package:flutter/material.dart';
import 'login_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final ScrollController _scrollController = ScrollController();

  // Scroll smoothly to a specific section
  void _scrollToSection(double position) {
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Loan EMI Calculator"),
        backgroundColor: Colors.blueAccent,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'overview') {
                _scrollToSection(400);
              } else if (value == 'how') {
                _scrollToSection(900);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'overview',
                child: Text('App Overview'),
              ),
              PopupMenuItem(
                value: 'how',
                child: Text('How to Calculate EMI'),
              ),
            ],
          ),
        ],
      ),

      // Scrollable Body
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            // 🔹 Centered Welcome and Button Section
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.85, // Full screen height
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Welcome to",
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.black87,
                      ),
                    ),
                    const Text(
                      "Loan EMI Calculator",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 15),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LoginPage()),
                        );
                      },
                      child: const Text(
                        "Go to Loan EMI Calculator",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 🔹 Hidden until user scrolls down
            Container(
              padding: const EdgeInsets.all(24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 60),
                  Text(
                    "📱 App Overview",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "The Loan EMI Calculator is a smart and user-friendly application "
                    "that helps users estimate their monthly repayment amount (EMI) "
                    "for various types of loans. By entering the principal amount, "
                    "interest rate, and loan tenure, the calculator provides an accurate "
                    "EMI value, along with a detailed breakdown of principal and interest components.\n\n"
                    "This app supports multiple types of loan calculators:\n\n"
                    "🏠 Home Loan Calculator – Calculates EMIs for purchasing or constructing a house.\n\n"
                    "🎓 Student Loan Calculator – Assists students and parents in managing education loans.\n\n"
                    "🚗 Car Loan Calculator – Helps users find EMIs for vehicle financing.\n\n"
                    "🏅 Gold Loan Calculator – Calculates EMIs based on loans secured by gold assets.\n\n"
                    "Overall, the Loan EMI Calculator simplifies financial decision-making "
                    "and empowers users to select the most suitable loan option.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),
                  SizedBox(height: 100),

                  // 🔹 How to Calculate EMI Section
                  Text(
                    "📊 How to Calculate EMI",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  SizedBox(height: 12),
                  Text(
                    "The Equated Monthly Installment (EMI) is a fixed payment made by a borrower "
                    "to repay a loan. It includes both principal and interest portions.\n\n"
                    "Formula:\n"
                    "EMI = [P × R × (1 + R)^N] / [(1 + R)^N – 1]\n\n"
                    "Where:\n"
                    "P = Principal Amount\n"
                    "R = Monthly Interest Rate (Annual Rate ÷ 12 ÷ 100)\n"
                    "N = Loan Tenure in Months\n\n"
                    "Example:\n"
                    "If P = ₹5,00,000, Annual Rate = 10%, Tenure = 5 years (60 months):\n"
                    "R = 10 / 12 / 100 = 0.00833, N = 60\n"
                    "EMI = ₹10,624 approximately.\n\n"
                    "This means the borrower will pay ₹10,624 per month for 5 years.\n\n"
                    "Calculating EMI helps borrowers plan finances, compare offers, "
                    "and make informed loan decisions effectively.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),
                  SizedBox(height: 80),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
