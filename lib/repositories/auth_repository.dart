import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_study_companion/models/user_model.dart';
import 'package:smart_study_companion/services/firebase_auth_service.dart';
import 'package:smart_study_companion/services/firebase_storage_service.dart';
import 'package:smart_study_companion/services/firestore_service.dart';

class AuthRepository {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();
  final FirebaseStorageService _storageService = FirebaseStorageService();

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<UserModel?> login(String email, String password) async {
    UserCredential credential =
        await _authService.signInWithEmailAndPassword(email, password);

    if (credential.user != null) {
      return await _firestoreService.getUser(credential.user!.uid);
    }
    return null;
  }

  Future<UserModel?> signUp({
    required String fullName,
    required String email,
    required String password,
    required String classSelection,
    String? semester,
    Uint8List? profileImageBytes,
  }) async {
    UserCredential credential =
        await _authService.createUserWithEmailAndPassword(email, password);

    if (credential.user != null) {
      String? profileImageUrl;

      // Profile image is optional on signup
      if (profileImageBytes != null) {
        // Upload AFTER account creation so we have a valid uid
        profileImageUrl = await _storageService.uploadProfileImage(
          credential.user!.uid,
          profileImageBytes,
        );
      }

      final userModel = UserModel(
        uid: credential.user!.uid,
        fullName: fullName,
        email: email,
        profileImageUrl: profileImageUrl,
        classSelection: classSelection,
        semester: semester,
        role: 'user',
      );

      await _firestoreService.saveUser(userModel);
      return userModel;
    }
    return null;
  }

  Future<UserModel> updateProfile(
    UserModel currentUser, {
    String? fullName,
    String? classSelection,
    String? semester,
    Uint8List? profileImageBytes,
    bool? notificationsEnabled,
    String? reminderTime,
  }) async {
    // Upload new image first if one was selected
    String? profileImageUrl = currentUser.profileImageUrl;
    if (profileImageBytes != null) {
      profileImageUrl = await _storageService.uploadProfileImage(
        currentUser.uid,
        profileImageBytes,
      );
    }

    final updatedUser = currentUser.copyWith(
      fullName: fullName ?? currentUser.fullName,
      classSelection: classSelection ?? currentUser.classSelection,
      semester: semester ?? currentUser.semester,
      profileImageUrl: profileImageUrl,
      notificationsEnabled:
          notificationsEnabled ?? currentUser.notificationsEnabled,
      reminderTime: reminderTime ?? currentUser.reminderTime,
    );

    // Persist the updated user (including new profileImageUrl) to Firestore
    await _firestoreService.updateUser(updatedUser);
    return updatedUser;
  }

  Future<void> logout() async {
    await _authService.signOut();
  }

  Future<UserModel?> getCurrentUser() async {
    User? user = _authService.currentUser;
    if (user != null) {
      return await _firestoreService.getUser(user.uid);
    }
    return null;
  }
}
