import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'users_v2'; // upgraded key
  static const String _loggedInUserKey = 'logged_in_user';

  /// Register a new user
  static Future<String?> register(
      String username, String password, String email, String phone) async {
    final sp = await SharedPreferences.getInstance();

    // Load existing users
    final raw = sp.getString(_usersKey);
    final List<dynamic> users = raw != null ? jsonDecode(raw) : [];

    // Check if username already exists
    if (users.any((u) => u["username"] == username)) {
      return 'Username already exists';
    }

    // Save new user profile (with default profile fields)
    users.add({
      "username": username,
      "password": password,
      "email": email,
      "phone": phone,
      "themeColor": null,
      "avatar": null,
      "customImage": null,
      "completedQuizzes": [], // 👈 track attempted quizzes
    });

    await sp.setString(_usersKey, jsonEncode(users));

    // Auto-login after register
    await sp.setString(_loggedInUserKey, username);

    return null; // success
  }

  /// Login a user
  static Future<String?> login(String username, String password) async {
    final sp = await SharedPreferences.getInstance();

    final raw = sp.getString(_usersKey);
    if (raw == null) return 'No users registered';
    final List<dynamic> users = jsonDecode(raw);

    // Find matching user
    final user = users.firstWhere(
      (u) => u["username"] == username,
      orElse: () => null,
    );

    if (user == null) {
      return 'Username not found';
    }

    if (user["password"] != password) {
      return 'Incorrect password';
    }

    await sp.setString(_loggedInUserKey, username);
    return null;
  }

  /// Logout user
  static Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_loggedInUserKey);
    print("User logged out. Current user cleared.");
  }

  /// Get current logged in user profile
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final sp = await SharedPreferences.getInstance();
    final currentUsername = sp.getString(_loggedInUserKey);

    if (currentUsername == null) return null;

    final raw = sp.getString(_usersKey);
    if (raw == null) return null;

    final List<dynamic> users = jsonDecode(raw);
    return users.firstWhere(
      (u) => u["username"] == currentUsername,
      orElse: () => null,
    );
  }

  /// Get just the username
  static Future<String?> getUsername() async {
    final user = await getCurrentUser();
    return user?["username"];
  }

  /// Save updated user profile back to SharedPreferences
  static Future<void> _saveUser(Map<String, dynamic> updatedUser) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    if (raw == null) return;

    final List<dynamic> users = jsonDecode(raw);
    final index = users.indexWhere((u) => u["username"] == updatedUser["username"]);
    if (index != -1) {
      users[index] = updatedUser;
      await sp.setString(_usersKey, jsonEncode(users));
    }
  }

  /// Mark quiz as completed
  static Future<void> markQuizCompleted(String quizId) async {
    final user = await getCurrentUser();
    if (user == null) return;

    final completed = List<String>.from(user["completedQuizzes"] ?? []);
    if (!completed.contains(quizId)) {
      completed.add(quizId);
      user["completedQuizzes"] = completed;
      await _saveUser(user);
    }
  }

  /// Check if quiz is already completed
  static Future<bool> hasCompletedQuiz(String quizId) async {
    final user = await getCurrentUser();
    if (user == null) return false;
    final completed = List<String>.from(user["completedQuizzes"] ?? []);
    return completed.contains(quizId);
  }

  /// (Other existing methods remain unchanged) ...

  static Future<void> setUsername(String newUsername) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    if (raw == null) return;

    final List<dynamic> users = jsonDecode(raw);
    final currentUsername = sp.getString(_loggedInUserKey);
    if (currentUsername == null) return;

    final index = users.indexWhere((u) => u["username"] == currentUsername);
    if (index == -1) return;

    users[index]["username"] = newUsername;

    await sp.setString(_usersKey, jsonEncode(users));
    await sp.setString(_loggedInUserKey, newUsername);
  }

  static Future<void> setThemeColor(String colorHex) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    if (raw == null) return;

    final List<dynamic> users = jsonDecode(raw);
    final currentUsername = sp.getString(_loggedInUserKey);
    if (currentUsername == null) return;

    final index = users.indexWhere((u) => u["username"] == currentUsername);
    if (index == -1) return;

    users[index]["themeColor"] = colorHex;
    await sp.setString(_usersKey, jsonEncode(users));
  }

  static Future<void> setAvatar(String avatar) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    if (raw == null) return;

    final List<dynamic> users = jsonDecode(raw);
    final currentUsername = sp.getString(_loggedInUserKey);
    if (currentUsername == null) return;

    final index = users.indexWhere((u) => u["username"] == currentUsername);
    if (index == -1) return;

    users[index]["avatar"] = avatar;
    users[index]["customImage"] = null;
    await sp.setString(_usersKey, jsonEncode(users));
  }

  static Future<void> setCustomImage(String path) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    if (raw == null) return;

    final List<dynamic> users = jsonDecode(raw);
    final currentUsername = sp.getString(_loggedInUserKey);
    if (currentUsername == null) return;

    final index = users.indexWhere((u) => u["username"] == currentUsername);
    if (index == -1) return;

    users[index]["customImage"] = path;
    users[index]["avatar"] = null;
    await sp.setString(_usersKey, jsonEncode(users));
  }

  static Future<bool> hasAnyUsers() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_usersKey);
    return raw != null && raw.isNotEmpty;
  }
}
