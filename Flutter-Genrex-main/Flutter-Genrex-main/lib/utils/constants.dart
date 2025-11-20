import 'package:flutter/material.dart';

class AppConstants {
  // API Configuration
  static const String apiName = 'Jamendo';
  static const String apiBaseUrl = 'https://api.jamendo.com/v3.0';
  
  // App Colors
  static const Color primaryColor = Colors.deepPurple;
  static const Color accentColor = Colors.purpleAccent;
  static final Color backgroundColor = Colors.grey[50]!;
  
  // App Theme
  static ThemeData get appTheme => ThemeData(
    useMaterial3: true,
    primarySwatch: Colors.deepPurple,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
    ),
  );

  // App Strings
  static const String appName = 'GenreX Music';
  static const String appTagline = 'Discover Music by Genre';
  static const String noInternetMessage = 'No internet connection';
  static const String errorMessage = 'Something went wrong';
  static const String retryMessage = 'Retry';
  static const String loadingMessage = 'Loading...';
  static const String noSongsMessage = 'No songs found';
  static const String searchHint = 'Search songs, artists...';
  
  // Feature flags
  static const bool enableSearch = true;
  static const bool enableDownload = false;
  static const bool enableFavorites = false;
}