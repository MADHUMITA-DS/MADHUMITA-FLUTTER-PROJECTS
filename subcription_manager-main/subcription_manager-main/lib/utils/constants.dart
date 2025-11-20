import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = "Subscription Manager";

  // Colors
  static const Color primaryColor = Colors.blue;
  static const Color secondaryColor = Colors.blueAccent;
  static const Color textColor = Colors.black87;
  static const Color greyColor = Colors.grey;

  // Padding
  static const double defaultPadding = 16.0;

  // Dummy Data (for frontend testing)
  static const List<Map<String, dynamic>> demoSubscriptions = [
    {"name": "Netflix", "cost": "₹499/month", "next": "12 Sep 2025"},
    {"name": "Spotify", "cost": "₹199/month", "next": "15 Sep 2025"},
    {"name": "Amazon Prime", "cost": "₹1499/year", "next": "20 Dec 2025"},
  ];
}
