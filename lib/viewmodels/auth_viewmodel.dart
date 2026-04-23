import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/local/local_storage_service.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final LocalStorageService _storage = LocalStorageService();

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  AuthViewModel() {
    _auth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser != null) {
        final localData = _storage.getUser();
        if (localData != null && localData['id'] == firebaseUser.uid) {
          _user = UserModel.fromJson(localData);
        } else {
          _user = UserModel(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            name: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0],
            photoUrl: firebaseUser.photoURL,
            photoBase64: localData != null ? localData['photoBase64'] : null,
          );
        }
      } else {
        _user = null;
      }
      notifyListeners();
    });
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final firebaseUser = credential.user;
      if (firebaseUser != null) {
        _user = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? email.split('@')[0],
          photoUrl: firebaseUser.photoURL,
        );
        await _storage.saveUser(_user!.toJson());
      }

      _isLoading = false;
      notifyListeners();
      return true;

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      debugPrint('❌ Login error code: ${e.code}');
      debugPrint('❌ Login error message: ${e.message}');

      switch (e.code) {
        case 'invalid-credential':
          _error = 'Email or password is incorrect.';
          break;
        case 'user-not-found':
          _error = 'No account found with this email.';
          break;
        case 'wrong-password':
          _error = 'Incorrect password.';
          break;
        case 'invalid-email':
          _error = 'Invalid email address.';
          break;
        case 'user-disabled':
          _error = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          _error = 'Too many attempts. Try again later.';
          break;
        case 'network-request-failed':
          _error = 'Network error. Check your internet.';
          break;
        case 'channel-error':
          _error = 'Please enter email and password.';
          break;
        default:
          _error = e.message ?? 'Login failed. Try again.';
      }
      notifyListeners();
      return false;

    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint('❌ Unexpected error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user?.updateDisplayName(name.trim());

      _user = UserModel(
        id: credential.user!.uid,
        email: email,
        name: name,
      );

      await _storage.saveUser(_user!.toJson());

      _isLoading = false;
      notifyListeners();
      return true;

    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      debugPrint('❌ Register error code: ${e.code}');

      switch (e.code) {
        case 'email-already-in-use':
          _error = 'Account already exists with this email.';
          break;
        case 'weak-password':
          _error = 'Password too weak. Use 6+ characters.';
          break;
        case 'invalid-email':
          _error = 'Invalid email address.';
          break;
        default:
          _error = e.message ?? 'Registration failed.';
      }
      notifyListeners();
      return false;

    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      debugPrint('❌ Unexpected error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile({String? name, String? phone, String? photoBase64}) async {
    if (_user == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      await _auth.currentUser?.updateDisplayName(name);
      _user = UserModel(
        id: _user!.id,
        email: _user!.email,
        name: name ?? _user!.name,
        phone: phone ?? _user!.phone,
        photoUrl: _user!.photoUrl,
        photoBase64: photoBase64 ?? _user!.photoBase64,
        createdAt: _user!.createdAt,
      );
      await _storage.saveUser(_user!.toJson());
    } catch (e) {
      _error = 'Failed to update profile.';
      debugPrint('❌ Update profile error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _auth.signOut();
    await _storage.clearUser();
    _user = null;

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
