// backend/session_manager.dart
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static const String _keyUserId = 'user_id';
  static const String _keyUserName = 'user_name';
  static const String _keyUserEmail = 'user_email';
  static const String _keyRememberMe = 'remember_me';

  static Future<void> saveUserSession(int userId, String name, String email, {bool rememberMe = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserId, userId);
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setBool(_keyRememberMe, rememberMe);
    print('Session saved - User: $name, Remember: $rememberMe'); // Debug
  }

  static Future<Map<String, dynamic>?> getUserSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt(_keyUserId);
      final userName = prefs.getString(_keyUserName);
      final userEmail = prefs.getString(_keyUserEmail);

      if (userId != null && userName != null && userEmail != null) {
        return {
          'userId': userId,
          'name': userName,
          'email': userEmail,
        };
      }
      return null;
    } catch (e) {
      print('Error getting user session: $e');
      return null;
    }
  }

  static Future<bool> isRememberMeEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_keyRememberMe) ?? false;
    } catch (e) {
      print('Error checking remember me: $e');
      return false;
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserEmail);
    // Don't clear remember me preference
    print('Session cleared'); // Debug
  }

  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('All data cleared'); // Debug
  }
}