// simple demo auth using SharedPreferences (not production-secure)
// For production, use Firebase Auth or flutter_secure_storage.
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const _userPrefix = 'user_';
  static const _loggedInKey = 'logged_in_user';

  // Sign up: returns true if created, false if user exists
  static Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_userPrefix$email';
    if (prefs.containsKey(key)) return false;
    final value = jsonEncode({'name': name, 'password': password});
    await prefs.setString(key, value);
    // auto-login
    await prefs.setString(_loggedInKey, email);
    return true;
  }

  // Login: returns true if credentials match
  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_userPrefix$email';
    if (!prefs.containsKey(key)) return false;
    final data = jsonDecode(prefs.getString(key)!);
    if (data['password'] == password) {
      await prefs.setString(_loggedInKey, email);
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
  }

  static Future<String?> currentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_loggedInKey);
  }

  static Future<String?> currentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_loggedInKey);
    if (email == null) return null;
    final key = '$_userPrefix$email';
    if (!prefs.containsKey(key)) return null;
    final data = jsonDecode(prefs.getString(key)!);
    return data['name'] as String?;
  }
}
