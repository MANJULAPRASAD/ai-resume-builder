import 'package:ai_resume/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  // ✅ Add these missing declarations
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String? _error;

  // Getters
  User? get user => _user;
  String? get error => _error;

  // Constructor - move this BEFORE the getter
  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  // Current user as UserModel (getter after constructor)
  UserModel? get currentUser {
    if (_user == null) return null;
    return UserModel(
      id: _user!.uid,
      email: _user!.email ?? '',
      name: _user!.displayName,
      photoUrl: _user!.photoURL,
    );
  }

  // Sign in with email
  Future<bool> signInWithEmail(String email, String password) async {
    try {
      _error = null;
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    }
  }

  // Register with email
  Future<bool> registerWithEmail(String email, String password, String name) async {
    try {
      _error = null;
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await result.user?.updateDisplayName(name);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _getErrorMessage(e.code);
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password.';
      case 'email-already-in-use':
        return 'Email already in use.';
      case 'weak-password':
        return 'Password too weak.';
      default:
        return 'Login failed.';
    }
  }
}