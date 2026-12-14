import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfileImage(String userId, Uint8List imageBytes) async {
    try {
      final Reference ref =
          _storage.ref().child('profile_images').child('$userId.jpg');

      // ── FIX: Provide explicit content-type metadata ────────────────────────
      // Without this, Firebase Storage security rules that check
      // request.resource.contentType.matches('image/.*') will silently reject
      // the upload, causing the UploadTask to hang indefinitely (infinite
      // loading).
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'uploadedBy': userId},
      );

      final UploadTask uploadTask = ref.putData(imageBytes, metadata);

      // ── FIX: Apply a 60-second timeout so the loading spinner always stops ──
      final TaskSnapshot snapshot = await uploadTask.timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          uploadTask.cancel();
          throw Exception(
              'Upload timed out. Please check your connection and try again.');
        },
      );

      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      // Translate Firebase Storage error codes into human-readable messages
      final msg = _storageErrorMessage(e.code);
      throw Exception(msg);
    } catch (e) {
      rethrow;
    }
  }

  String _storageErrorMessage(String code) {
    switch (code) {
      case 'storage/unauthorized':
        return 'Permission denied. Please contact support.';
      case 'storage/canceled':
        return 'Upload was cancelled.';
      case 'storage/quota-exceeded':
        return 'Storage quota exceeded.';
      case 'storage/invalid-checksum':
        return 'File was corrupted during upload. Please try again.';
      case 'storage/retry-limit-exceeded':
        return 'Upload failed after multiple retries. Check your connection.';
      default:
        return 'Failed to upload profile image ($code). Please try again.';
    }
  }
}
