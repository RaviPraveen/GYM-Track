import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  static const _profileSaveTimeout = Duration(seconds: 15);

  final _authService = AuthService();

  late final Stream<User?> authStateChanges = _authService.authStateChanges();

  bool _isRegistering = false;
  bool _isSigningIn = false;
  bool _isSigningOut = false;
  String? _pendingProfileUid;

  bool get isRegistering => _isRegistering;
  bool get isSigningIn => _isSigningIn;
  bool get isBusy => _isRegistering || _isSigningIn || _isSigningOut;
  String get profileEmail => _authService.currentUser?.email ?? '';

  Future<String> readProfileName() {
    return _authService.readProfileName();
  }

  Future<String?> saveProfileName(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return 'Enter your full name.';

    try {
      await _authService.saveProfileName(trimmedName);
      return null;
    } on FirebaseException {
      return 'Could not save your name. Try again.';
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isBusy) {
      return 'Please wait for the current request to finish.';
    }

    _isRegistering = true;
    notifyListeners();

    User? registeredUser;
    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null && currentUser.uid == _pendingProfileUid) {
        if (currentUser.email?.toLowerCase() != email.toLowerCase()) {
          return 'Use the email you registered with to finish saving your profile.';
        }
        registeredUser = currentUser;
      } else {
        registeredUser = await _authService.register(
          email: email,
          password: password,
        );
        _pendingProfileUid = registeredUser.uid;
      }

      await _authService
          .saveRegistrationProfile(registeredUser, name.trim())
          .timeout(_profileSaveTimeout);
      _pendingProfileUid = null;
      return null;
    } on TimeoutException {
      if (registeredUser != null) {
        return 'Account created. Profile setup is taking longer than expected. Tap Register to retry.';
      }
      return 'Account creation timed out. Try again.';
    } on FirebaseException catch (error) {
      if (registeredUser != null) {
        return 'Account created, but the profile could not be saved. Tap Register to retry.';
      }

      switch (error.code) {
        case 'email-already-in-use':
          return 'An account already exists for this email.';
        case 'weak-password':
          return 'Choose a stronger password.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'network-request-failed':
          return 'Check your internet connection and try again.';
        default:
          return 'Could not create your account. Try again.';
      }
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (isBusy) {
      return 'Please wait for the current request to finish.';
    }

    _isSigningIn = true;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (error) {
      switch (error.code) {
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          return 'Incorrect email or password.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'network-request-failed':
          return 'Check your internet connection and try again.';
        case 'too-many-requests':
          return 'Too many attempts. Try again later.';
        default:
          return 'Could not sign in. Try again.';
      }
    } finally {
      _isSigningIn = false;
      notifyListeners();
    }
  }

  Future<String?> signOut() async {
    if (isBusy) {
      return 'Please wait for the current request to finish.';
    }

    _isSigningOut = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _pendingProfileUid = null;
      return null;
    } on FirebaseAuthException {
      return 'Could not sign out. Try again.';
    } finally {
      _isSigningOut = false;
      notifyListeners();
    }
  }
}
