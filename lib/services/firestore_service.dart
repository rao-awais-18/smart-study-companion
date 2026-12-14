import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_study_companion/models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const Duration _timeout = Duration(seconds: 30);

  Future<void> saveUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toMap())
          .timeout(
            _timeout,
            onTimeout: () => throw Exception(
                'Save timed out. Please check your connection.'),
          );
    } catch (e) {
      throw Exception('Failed to save user data: $e');
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toMap(), SetOptions(merge: true))
          .timeout(
            _timeout,
            onTimeout: () => throw Exception(
                'Update timed out. Please check your connection.'),
          );
    } catch (e) {
      throw Exception('Failed to update user data: $e');
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get()
          .timeout(
            _timeout,
            onTimeout: () =>
                throw Exception('Fetch timed out. Please check your connection.'),
          );
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch user data: $e');
    }
  }
}
