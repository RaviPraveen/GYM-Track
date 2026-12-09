import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileService {
  Future<String?> readName(String uid) async {
    final profile = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final name = profile.data()?['name'];
    return name is String && name.trim().isNotEmpty ? name : null;
  }

  Future<void> saveName({
    required String uid,
    required String name,
    required String email,
  }) {
    return FirebaseFirestore.instance.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
    }, SetOptions(merge: true));
  }

  Future<void> createIfMissing({
    required String uid,
    required String name,
    required String email,
  }) async {
    final firestore = FirebaseFirestore.instance;
    final profile = firestore.collection('users').doc(uid);

    await firestore.runTransaction<void>((transaction) async {
      final existingProfile = await transaction.get(profile);
      if (!existingProfile.exists) {
        transaction.set(profile, {'uid': uid, 'name': name, 'email': email});
      }
    });
  }
}
