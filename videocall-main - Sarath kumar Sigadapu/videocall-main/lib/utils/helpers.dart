import 'package:flutter/material.dart';

/// Show a SnackBar message from anywhere in the app.
void showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ),
  );
}

/// Show a simple AlertDialog
Future<void> showAlert(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

/// Log debug messages only in debug mode
void logDebug(String message) {
  assert(() {
    debugPrint('DEBUG: $message');
    return true;
  }());
}
