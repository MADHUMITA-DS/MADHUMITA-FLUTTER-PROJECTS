import 'dart:convert';
import 'package:http/http.dart' as http;

class LoanService {
  // --------------------------
  // Base URL for Android emulator
  // --------------------------
  static const String _baseUrlEmulator = "http://10.0.2.2:3000";

  final String baseUrl;

  // Constructor (always uses emulator)
  LoanService() : baseUrl = _baseUrlEmulator;

  // --------------------------
  // Function to calculate EMI
  // --------------------------
  Future<double?> calculateEMI(double principal, double rate, int tenure) async {
    final url = Uri.parse('$baseUrl/calculateEMI');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'principal': principal,
          'rate': rate,
          'tenure': tenure,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['emi']; // API returns {"emi": 8791.59}
      } else {
        print('Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception: $e');
      return null;
    }
  }

  // --------------------------
  // Function to save loan details
  // --------------------------
  Future<bool> saveLoanDetails(Map<String, dynamic> loanData) async {
    final url = Uri.parse('$baseUrl/saveLoanDetails');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(loanData),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print('Failed to save loan details. Status code: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Exception: $e');
      return false;
    }
  }
}
