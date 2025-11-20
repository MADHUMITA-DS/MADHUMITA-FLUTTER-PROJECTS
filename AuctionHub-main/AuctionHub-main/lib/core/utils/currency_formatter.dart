import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _formatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  static final _compactFormatter = NumberFormat.compact(locale: 'en_IN');

  // Format currency with symbol
  static String format(double amount) {
    return _formatter.format(amount);
  }

  // Format currency without symbol
  static String formatWithoutSymbol(double amount) {
    return NumberFormat('#,##,##0', 'en_IN').format(amount);
  }

  // Format currency with decimals
  static String formatWithDecimals(double amount, {int decimals = 2}) {
    final formatter = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: decimals,
      locale: 'en_IN',
    );
    return formatter.format(amount);
  }

  // Format compact (e.g., 1.5K, 2M)
  static String formatCompact(double amount) {
    return '₹${_compactFormatter.format(amount)}';
  }

  // Parse currency string to double
  static double? parse(String value) {
    try {
      // Remove currency symbols and commas
      final cleanValue = value.replaceAll(RegExp(r'[₹,\s]'), '');
      return double.tryParse(cleanValue);
    } catch (e) {
      return null;
    }
  }

  // Format percentage
  static String formatPercentage(double value, {int decimals = 2}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  // Calculate percentage
  static double calculatePercentage(double value, double total) {
    if (total == 0) return 0;
    return (value / total) * 100;
  }

  // Format with sign (+ or -)
  static String formatWithSign(double amount) {
    final formatted = format(amount.abs());
    return amount >= 0 ? '+$formatted' : '-$formatted';
  }
}
