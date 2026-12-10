import 'package:firebase_auth/firebase_auth.dart';

class AuthController {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  Future<User> startSession() async {
    final existingUser = await _auth.authStateChanges().first;
    if (existingUser != null) return existingUser;

    final credential = await _auth.signInAnonymously();
    return credential.user!;
  }
}
