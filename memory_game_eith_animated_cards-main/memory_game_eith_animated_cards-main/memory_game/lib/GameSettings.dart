import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GameSettings with ChangeNotifier {
  bool isOnline = true;
  bool isDarkMode = true;
  bool musicOn = true;
  bool vibrationOn = true;

  void checkConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    isOnline = connectivityResult != ConnectivityResult.none;
    notifyListeners();
  }

  void toggleDarkMode() {
    isDarkMode = !isDarkMode;
    notifyListeners();
    _saveSettings();
  }

  void toggleMusic() {
    musicOn = !musicOn;
    notifyListeners();
    _saveSettings();
  }

  void toggleVibration() {
    vibrationOn = !vibrationOn;
    notifyListeners();
    _saveSettings();
  }

  _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', isDarkMode);
    prefs.setBool('musicOn', musicOn);
    prefs.setBool('vibrationOn', vibrationOn);
  }

  loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('darkMode') ?? true;
    musicOn = prefs.getBool('musicOn') ?? true;
    vibrationOn = prefs.getBool('vibrationOn') ?? true;
    notifyListeners();
  }
}
