import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'profile_service.dart';

class AuthService {
  final _profileService = ProfileService();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges().map((user) {
      if (user != null) {
        unawaited(_restoreProfile(user));
      }
      return user;
    });
  }

  Future<User> register({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!;
  }

  Future<void> saveRegistrationProfile(User user, String name) async {
    if (user.displayName != name) {
      await user.updateDisplayName(name);
    }
    await _createProfile(user, name);
  }

  Future<void> _createProfile(User user, String name) {
    return _profileService.createIfMissing(
      uid: user.uid,
      name: name,
      email: user.email!,
    );
  }

  Future<void> _restoreProfile(User user) async {
    final name = user.displayName?.trim();
    if (name == null || name.isEmpty || user.email == null) {
      return;
    }

    try {
      await _createProfile(user, name);
    } on FirebaseException {
      // A future sign-in or app restart can retry the profile sync.
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<String> readProfileName() async {
    final user = currentUser;
    if (user == null) return '';

    final name = await _profileService.readName(user.uid);
    return name ?? user.displayName ?? '';
  }

  Future<void> saveProfileName(String name) async {
    final user = currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(code: 'no-signed-in-user');
    }

    await _profileService.saveName(uid: user.uid, name: name, email: email);
  }

  Future<void> signOut() {
    return _auth.signOut();
  }
}
