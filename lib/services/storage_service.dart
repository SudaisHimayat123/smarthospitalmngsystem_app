import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService({FirebaseStorage? firebaseStorage})
      : _firebaseStorage = firebaseStorage ?? FirebaseStorage.instance;

  final FirebaseStorage _firebaseStorage;
  final ImagePicker _imagePicker = ImagePicker();
  final Uuid _uuid = const Uuid();

  Future<String?> uploadProfileImage({required String userId, required XFile imageFile}) async {
    final fileName = '${userId}_${_uuid.v4()}';
    final ref = _firebaseStorage.ref().child('profiles/$userId/$fileName');
    final uploadTask = await ref.putFile(File(imageFile.path));
    return uploadTask.ref.getDownloadURL();
  }

  Future<String?> uploadFile({required String path, required XFile imageFile}) async {
    final ref = _firebaseStorage.ref().child(path);
    final uploadTask = await ref.putFile(File(imageFile.path));
    return uploadTask.ref.getDownloadURL();
  }

  Future<String?> uploadBytes({required String path, required Uint8List bytes, String? contentType}) async {
    final ref = _firebaseStorage.ref().child(path);
    final metadata = contentType != null ? SettableMetadata(contentType: contentType) : null;
    final uploadTask = await ref.putData(bytes, metadata);
    return uploadTask.ref.getDownloadURL();
  }

  Future<void> deleteFile(String url) async {
    try {
      final ref = _firebaseStorage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // Ignore if file doesn't exist
    }
  }

  Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) async {
    return _imagePicker.pickImage(source: source, imageQuality: 85);
  }
}
