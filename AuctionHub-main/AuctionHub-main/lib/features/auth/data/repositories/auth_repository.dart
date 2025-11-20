import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user (FIXED - now actually fetches from Firestore)
  Future<UserModel?> get currentUser async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('⚠️ No authenticated user found');
        return null;
      }

      debugPrint('🔵 Fetching current user data for: ${user.uid}');
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        debugPrint('⚠️ User document not found in Firestore');
        return null;
      }

      final userModel = UserModel.fromFirestore(userDoc);
      debugPrint(
          '✅ Current user loaded: ${userModel.name} (${userModel.role})');
      return userModel;
    } catch (e) {
      debugPrint('❌ Error fetching current user: $e');
      return null;
    }
  }

  // Auth state changes stream
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  // Email/Password Registration (IMPROVED)
  Future<UserModel> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      debugPrint('🔵 Starting registration for: $email (Role: $role)');

      // Input validation
      if (name.trim().isEmpty) {
        throw 'Please enter your name';
      }
      if (name.trim().length < 2) {
        throw 'Name must be at least 2 characters';
      }
      if (password.length < 6) {
        throw 'Password must be at least 6 characters';
      }
      if (!['buyer', 'seller'].contains(role)) {
        throw 'Invalid role. Must be buyer or seller';
      }

      // Create Firebase Auth account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCredential.user!;
      debugPrint('✅ User created in Firebase Auth: ${user.uid}');

      // Update Firebase Auth display name
      await user.updateDisplayName(name.trim());
      debugPrint('✅ Display name updated in Firebase Auth');

      // Create user document in Firestore
      final userModel = UserModel(
        id: user.uid,
        email: email.trim(),
        name: name.trim(),
        role: role,
        createdAt: DateTime.now(),
        isEmailVerified: false,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toFirestore());

      debugPrint('✅ User document created in Firestore');
      debugPrint('📊 User role: $role');

      // Send email verification
      try {
        await user.sendEmailVerification();
        debugPrint('✅ Verification email sent to: $email');
      } catch (e) {
        debugPrint('⚠️ Could not send verification email: $e');
        // Don't throw here - account is still created
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Registration error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint('❌ Unexpected registration error: $e');
      rethrow;
    }
  }

  // Email/Password Login (IMPROVED)
  Future<UserModel> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('🔵 Starting login for: $email');

      // Input validation
      if (email.trim().isEmpty) {
        throw 'Please enter your email';
      }
      if (password.isEmpty) {
        throw 'Please enter your password';
      }

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCredential.user!;
      debugPrint('✅ Firebase Auth successful for: ${user.uid}');
      debugPrint('📧 Email verified: ${user.emailVerified}');

      // Fetch user data from Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        debugPrint('❌ User document not found in Firestore');
        // Sign out if no Firestore document
        await _auth.signOut();
        throw 'User profile not found. Please contact support.';
      }

      // Update last login and verification status
      await _firestore.collection('users').doc(user.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
        'isEmailVerified': user.emailVerified,
      });

      debugPrint('✅ Firestore updated with login info');

      final userModel = UserModel.fromFirestore(userDoc);
      debugPrint('✅ User model loaded - Role: ${userModel.role}');

      return userModel;
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Login error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      debugPrint('❌ Unexpected login error: $e');
      rethrow;
    }
  }

  // Google Sign In (IMPROVED)
  Future<UserModel> signInWithGoogle(String role) async {
    try {
      debugPrint('🔵 Starting Google Sign-In with role: $role');

      if (!['buyer', 'seller'].contains(role)) {
        throw 'Invalid role. Must be buyer or seller';
      }

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        debugPrint('⚠️ Google sign-in cancelled by user');
        throw 'Google sign in cancelled';
      }

      debugPrint('✅ Google account selected: ${googleUser.email}');

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;

      debugPrint('✅ Firebase Auth with Google successful: ${user.uid}');

      // Check if user exists
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        debugPrint('🔵 Creating new user document for Google user');

        // Create new user
        final userModel = UserModel(
          id: user.uid,
          email: user.email!,
          name: user.displayName ?? 'Google User',
          role: role,
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
          isEmailVerified: user.emailVerified,
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toFirestore());

        debugPrint('✅ New Google user created in Firestore');
        return userModel;
      } else {
        debugPrint('✅ Existing Google user found in Firestore');

        // Update last login
        await _firestore.collection('users').doc(user.uid).update({
          'lastLogin': FieldValue.serverTimestamp(),
          'isEmailVerified': user.emailVerified,
        });

        return UserModel.fromFirestore(userDoc);
      }
    } catch (e) {
      debugPrint('❌ Google sign-in error: $e');
      rethrow;
    }
  }

  // Facebook Sign In - PLACEHOLDER (Mobile only - not available on web)
  Future<UserModel> signInWithFacebook(String role) async {
    throw 'Facebook Sign-In is only available on mobile devices. Please use Email/Password or Google Sign-In on web.';
  }

  // Apple Sign In - PLACEHOLDER (Mobile only - not available on web)
  Future<UserModel> signInWithApple(String role) async {
    throw 'Apple Sign-In is only available on iOS/macOS devices. Please use Email/Password or Google Sign-In on web.';
  }

  // Sign Out (IMPROVED)
  Future<void> signOut() async {
    try {
      debugPrint('🔵 Signing out user: ${_auth.currentUser?.email}');

      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);

      debugPrint('✅ User signed out successfully from all providers');
    } catch (e) {
      debugPrint('❌ Sign out error: $e');
      // Don't throw - just log the error
      // User is still signed out from Firebase Auth
    }
  }

  // Password Reset (IMPROVED)
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      if (email.trim().isEmpty) {
        throw 'Please enter your email address';
      }

      debugPrint('🔵 Sending password reset email to: $email');

      await _auth.sendPasswordResetEmail(email: email.trim());

      debugPrint('✅ Password reset email sent');
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Password reset error: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  // Resend Email Verification (NEW)
  Future<void> resendVerificationEmail() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        throw 'No user is currently signed in';
      }

      if (user.emailVerified) {
        debugPrint('⚠️ Email already verified');
        throw 'Email is already verified';
      }

      debugPrint('🔵 Resending verification email to: ${user.email}');
      await user.sendEmailVerification();
      debugPrint('✅ Verification email resent');
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Resend verification error: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  // Reload user to check email verification (NEW)
  Future<bool> checkEmailVerification() async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        return false;
      }

      await user.reload();
      final reloadedUser = _auth.currentUser;

      debugPrint(
          '📧 Email verification status: ${reloadedUser?.emailVerified}');

      // Update Firestore
      if (reloadedUser != null) {
        await _firestore.collection('users').doc(reloadedUser.uid).update({
          'isEmailVerified': reloadedUser.emailVerified,
        });
      }

      return reloadedUser?.emailVerified ?? false;
    } catch (e) {
      debugPrint('❌ Check verification error: $e');
      return false;
    }
  }

  // Get User Stream (IMPROVED)
  Stream<UserModel?> getUserStream(String uid) {
    debugPrint('🔵 Setting up user stream for: $uid');

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        debugPrint('✅ User stream data received for: $uid');
        return UserModel.fromFirestore(doc);
      }
      debugPrint('⚠️ User document does not exist for: $uid');
      return null;
    }).handleError((error) {
      debugPrint('❌ User stream error: $error');
      return null;
    });
  }

  // Update User Profile (IMPROVED)
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? photoUrl,
    String? phone,
    String? address,
  }) async {
    try {
      debugPrint('🔵 Updating user profile for: $uid');

      final updates = <String, dynamic>{};

      if (name != null && name.trim().isNotEmpty) {
        updates['name'] = name.trim();
        // Also update Firebase Auth display name
        await _auth.currentUser?.updateDisplayName(name.trim());
      }

      if (photoUrl != null && photoUrl.trim().isNotEmpty) {
        updates['photoUrl'] = photoUrl.trim();
        // Also update Firebase Auth photo URL
        await _auth.currentUser?.updatePhotoURL(photoUrl.trim());
      }

      if (phone != null) updates['phone'] = phone.trim();
      if (address != null) updates['address'] = address.trim();

      if (updates.isNotEmpty) {
        updates['updatedAt'] = FieldValue.serverTimestamp();

        await _firestore.collection('users').doc(uid).update(updates);
        debugPrint('✅ User profile updated: ${updates.keys.join(", ")}');
      } else {
        debugPrint('⚠️ No updates to apply');
      }
    } catch (e) {
      debugPrint('❌ Profile update error: $e');
      throw 'Failed to update profile: $e';
    }
  }

  // Get User By ID (IMPROVED)
  Future<UserModel?> getUserById(String uid) async {
    try {
      debugPrint('🔵 Fetching user by ID: $uid');

      final doc = await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        debugPrint('✅ User found: $uid');
        return UserModel.fromFirestore(doc);
      }

      debugPrint('⚠️ User not found: $uid');
      return null;
    } catch (e) {
      debugPrint('❌ Fetch user error: $e');
      return null;
    }
  }

  // Delete Account (NEW)
  Future<void> deleteAccount(String password) async {
    try {
      final user = _auth.currentUser;

      if (user == null) {
        throw 'No user is currently signed in';
      }

      debugPrint('🔵 Deleting account for: ${user.email}');

      // Re-authenticate before deletion
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      debugPrint('✅ Re-authentication successful');

      // Delete Firestore document
      await _firestore.collection('users').doc(user.uid).delete();
      debugPrint('✅ Firestore document deleted');

      // Delete Firebase Auth account
      await user.delete();
      debugPrint('✅ Firebase Auth account deleted');
    } on FirebaseAuthException catch (e) {
      debugPrint('❌ Delete account error: ${e.code}');
      throw _handleAuthException(e);
    }
  }

  // Handle Auth Exceptions (IMPROVED)
  String _handleAuthException(FirebaseAuthException e) {
    final errorMessages = {
      'weak-password': 'Password is too weak. Use at least 6 characters.',
      'email-already-in-use': 'An account already exists with this email.',
      'user-not-found': 'No account found with this email.',
      'wrong-password': 'Incorrect password. Please try again.',
      'invalid-email': 'The email address is not valid.',
      'user-disabled': 'This account has been disabled.',
      'too-many-requests': 'Too many attempts. Please try again later.',
      'operation-not-allowed': 'This sign-in method is not enabled.',
      'invalid-credential': 'The credentials provided are invalid.',
      'network-request-failed': 'Network error. Check your connection.',
      'requires-recent-login': 'Please log in again to continue.',
      'account-exists-with-different-credential':
          'An account already exists with this email using a different sign-in method.',
    };

    return errorMessages[e.code] ??
        'Authentication error: ${e.message ?? "Please try again."}';
  }
}
