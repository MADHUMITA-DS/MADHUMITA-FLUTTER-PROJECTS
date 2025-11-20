import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('users');

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  UserProvider() {
    _init();
  }

  void _init() {
    // Listen to Firebase Auth changes (user logged in/out)
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        // User logged in, load profile from DB
        _loadUserProfile(user.uid);
      } else {
        // User logged out, clear current user
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserProfile(String uid) async {
    final snapshot = await _dbRef.child(uid).get();
    if (snapshot.exists) {
      try {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        _currentUser = UserModel.fromMap(uid, data);
        notifyListeners();
      } catch (e) {
        debugPrint('[UserProvider] Error parsing user profile: $e');
      }
    } else {
      debugPrint('[UserProvider] No user profile found for uid $uid');
      _currentUser = null;
      notifyListeners();
    }
  }

  /// Optionally, update user info in database
  Future<void> updateUser(UserModel user) async {
    await _dbRef.child(user.id).set(user.toMap());
    _currentUser = user;
    notifyListeners();
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
