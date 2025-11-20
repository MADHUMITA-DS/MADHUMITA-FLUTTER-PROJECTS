class ValidationHelper {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Enter email';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter valid email';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter password';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Enter name';
    if (value.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) return 'Enter amount';
    if (double.tryParse(value) == null) return 'Enter valid amount';
    return null;
  }

  static String? validateServiceName(String? value) {
    if (value == null || value.isEmpty) return 'Enter service name';
    return null;
  }
}