import 'package:flutter/material.dart';

class LoginService extends ChangeNotifier {
  String? name;
  String? email;

  void setCredentials({required String name, required String email}) {
    this.name = name;
    this.email = email;
    notifyListeners();
  }
}
