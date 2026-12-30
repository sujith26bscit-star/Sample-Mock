import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageUploadResult {
  const StorageUploadResult({
    required this.uploadedToFirebase,
    this.downloadUrl,
  });

  final bool uploadedToFirebase;
  final String? downloadUrl;
}

abstract class StorageService {
  bool get isFirebaseStorageReady;

  Future<StorageUploadResult> uploadProfileAvatar({
    required String userId,
    required String localFilePath,
  });
}

/// Uploads user media assets to Firebase Storage under `users/{userId}/`
/// and safely degrades to local file paths when Firebase is not configured.
class FirebaseStorageService implements StorageService {
  const FirebaseStorageService();

  @override
  bool get isFirebaseStorageReady => Firebase.apps.isNotEmpty;

  @override
  Future<StorageUploadResult> uploadProfileAvatar({
    required String userId,
    required String localFilePath,
  }) async {
    if (!isFirebaseStorageReady) {
      return const StorageUploadResult(uploadedToFirebase: false);
    }

    try {
      final file = File(localFilePath);
      if (!await file.exists()) {
        return const StorageUploadResult(uploadedToFirebase: false);
      }

      final ref = FirebaseStorage.instance
          .ref()
          .child('users')
          .child(userId)
          .child('avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');

      await ref.putFile(
        file,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final url = await ref.getDownloadURL();
      return StorageUploadResult(
        uploadedToFirebase: true,
        downloadUrl: url,
      );
    } catch (_) {
      return const StorageUploadResult(uploadedToFirebase: false);
    }
  }
}
