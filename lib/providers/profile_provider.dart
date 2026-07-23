import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({AuthenticationService? authService, StorageService? storageService})
      : _authService = authService ?? AuthenticationService(),
        _storageService = storageService ?? StorageService();

  final AuthenticationService _authService;
  final StorageService _storageService;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> updateProfileField(UserModel user) async {
    _setLoading(true);
    try {
      await _authService.updateProfile(user);
      return true;
    } catch (e) {
      _error = 'Unable to update profile.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> uploadProfileImage(String userId, XFile image) async {
    _setLoading(true);
    try {
      final url = await _storageService.uploadProfileImage(userId: userId, imageFile: image);
      return url;
    } catch (e) {
      _error = 'Failed to upload image.';
      return null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
