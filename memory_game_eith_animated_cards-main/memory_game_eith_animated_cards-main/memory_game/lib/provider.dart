import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

enum GameDifficulty { easy, medium, hard, advanced }

String difficultyKey(GameDifficulty d) {
  switch (d) {
    case GameDifficulty.easy:
      return 'easy';
    case GameDifficulty.medium:
      return 'medium';
    case GameDifficulty.hard:
      return 'hard';
    case GameDifficulty.advanced:
      return 'advanced';
  }
}

class GameSettings with ChangeNotifier {
  bool isOnline = true;
  bool isDarkMode = true;
  bool musicOn = true;
  bool vibrationOn = true;

  GameSettings() {
    loadSettings();
    checkConnection();
  }

  Future<void> checkConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    isOnline = connectivityResult != ConnectivityResult.none;
    notifyListeners();
  }

  void toggleOnline() {
    isOnline = !isOnline;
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

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('darkMode', isDarkMode);
    prefs.setBool('musicOn', musicOn);
    prefs.setBool('vibrationOn', vibrationOn);
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool('darkMode') ?? true;
    musicOn = prefs.getBool('musicOn') ?? true;
    vibrationOn = prefs.getBool('vibrationOn') ?? true;
    notifyListeners();
  }
}

class Achievements with ChangeNotifier {
  final Map<GameDifficulty, Set<int>> _completedLevels = {
    GameDifficulty.easy: {},
    GameDifficulty.medium: {},
    GameDifficulty.hard: {},
    GameDifficulty.advanced: {},
  };

  int totalMoves = 0;
  int pairsMatched = 0;

  Achievements() {
    loadProgress();
  }

  bool isLevelCompleted(GameDifficulty diff, int level) {
    return _completedLevels[diff]!.contains(level);
  }

  int completedCount(GameDifficulty diff) {
    return _completedLevels[diff]!.length;
  }

  void addCompleted(GameDifficulty diff, int level, int moves, int pairs) {
    if (!_completedLevels[diff]!.contains(level)) {
      _completedLevels[diff]!.add(level);
      totalMoves += moves;
      pairsMatched += pairs;
      notifyListeners();
      _saveProgress();
    }
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    for (var diff in _completedLevels.keys) {
      final key = 'completed_levels_${difficultyKey(diff)}';
      prefs.setStringList(
        key,
        _completedLevels[diff]!.map((e) => e.toString()).toList(),
      );
    }
    prefs.setInt('totalMoves', totalMoves);
    prefs.setInt('pairsMatched', pairsMatched);
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    for (var diff in _completedLevels.keys) {
      final key = 'completed_levels_${difficultyKey(diff)}';
      final list = prefs.getStringList(key) ?? [];
      _completedLevels[diff] = list
          .map((s) => int.tryParse(s) ?? 0)
          .where((v) => v > 0)
          .toSet();
    }
    totalMoves = prefs.getInt('totalMoves') ?? 0;
    pairsMatched = prefs.getInt('pairsMatched') ?? 0;
    notifyListeners();
  }
}

class ChatMessage {
  final String text;
  final String sender;
  final DateTime time;
  ChatMessage({required this.text, required this.sender})
    : time = DateTime.now();
}

class ChatProvider extends ChangeNotifier {
  final List<ChatMessage> messages = [];

  void sendMessage(String text, String sender, {bool simulateReply = true}) {
    messages.add(ChatMessage(text: text, sender: sender));
    notifyListeners();
    if (simulateReply) {
      Future.delayed(const Duration(milliseconds: 700), () {
        messages.add(
          ChatMessage(
            text:
                "Echo: I am an AI designed to help you with this game! How can I assist you further?",
            sender: "AI Assistant",
          ),
        );
        notifyListeners();
      });
    }
  }

  void clear() {
    messages.clear();
    notifyListeners();
  }
}
