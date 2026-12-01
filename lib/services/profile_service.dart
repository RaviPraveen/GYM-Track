import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileService {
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
