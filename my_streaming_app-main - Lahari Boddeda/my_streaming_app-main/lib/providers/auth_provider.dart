import 'package:flutter/foundation.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _username;
  String? _email;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  String? get email => _email;

  void login(String email, String password, String username) {
    _isLoggedIn = true;
    _email = email;
    _username = username;
    notifyListeners();
  }

  void signUp(String email, String password, String username) {
    _isLoggedIn = true;
    _email = email;
    _username = username;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _username = null;
    _email = null;
    notifyListeners();
  }
}
