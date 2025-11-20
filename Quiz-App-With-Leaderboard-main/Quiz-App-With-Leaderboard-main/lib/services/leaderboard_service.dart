import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class LeaderboardService {
  /// Save score for a user in a quiz
  static Future<void> saveScore(
    int score,
    String quizId,
    String username,
    Map<String, String>? answers,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList("scores") ?? [];

    // Decode existing scores
    List<Map<String, dynamic>> allScores =
        raw.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();

    // ✅ Check if user already attempted this quiz
    int existingIndex = allScores.indexWhere(
      (entry) => entry["quizId"] == quizId && entry["username"] == username,
    );

    if (existingIndex != -1) {
      // User already attempted — keep only the **highest score**
      if (score > allScores[existingIndex]["score"]) {
        allScores[existingIndex]["score"] = score;
        allScores[existingIndex]["date"] = DateTime.now().toIso8601String();
        allScores[existingIndex]["answers"] = answers ?? {};
      }
    } else {
      // First attempt → add new
      final attempt = {
        "quizId": quizId,
        "score": score,
        "answers": answers ?? {},
        "date": DateTime.now().toIso8601String(),
        "username": username,
      };
      allScores.add(attempt);
    }

    // Save back
    final updated = allScores.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList("scores", updated);
  }

  /// Get all leaderboard entries (raw)
  static Future<List<Map<String, dynamic>>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList("scores") ?? [];
    return raw.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  /// Get a specific quiz attempt for a user
  static Future<Map<String, dynamic>?> getAttempt(
      String quizId, String username) async {
    final all = await getAll();
    try {
      return all.firstWhere(
          (e) => e["quizId"] == quizId && e["username"] == username);
    } catch (e) {
      return null;
    }
  }
}
