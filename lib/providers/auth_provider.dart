import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthenticationService? authService})
      : _authService = authService ?? AuthenticationService();

  final AuthenticationService _authService;

  User? _firebaseUser;
  UserModel? _userModel;
  AuthStatus _status = AuthStatus.initial;
  bool _isLoading = false;
  String? _errorMessage;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  AuthStatus get status => _status;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null && _status == AuthStatus.authenticated;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _setLoading(true);
    await _authService.initializePersistence();

    _firebaseUser = _authService.currentUser;
    if (_firebaseUser != null) {
      _userModel = await _authService.getCurrentUserProfile();
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }

    _setLoading(false);
  }

  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final credential = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _firebaseUser = credential.user;
      if (_firebaseUser != null) {
        _userModel = await _authService.getCurrentUserProfile();
        _status = AuthStatus.authenticated;
        _setLoading(false);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
    } catch (e) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
    }

    _status = AuthStatus.unauthenticated;
    _setLoading(false);
    return false;
  }

  Future<bool> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserRole role,
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? address,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final credential = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        role: role,
        dateOfBirth: dateOfBirth,
        gender: gender,
        bloodGroup: bloodGroup,
        address: address,
      );

      _firebaseUser = credential.user;
      if (_firebaseUser != null) {
        _userModel = await _authService.getCurrentUserProfile();
        _status = AuthStatus.authenticated;
        _setLoading(false);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
    } catch (e) {
      _errorMessage = 'Unable to create your account right now.';
    }

    _firebaseUser = null;
    _userModel = null;
    _status = AuthStatus.unauthenticated;
    _setLoading(false);
    return false;
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
    } catch (e) {
      _errorMessage = 'Unable to send reset instructions. Please try again.';
    }

    _setLoading(false);
    return false;
  }

  Future<void> logout() async {
    _setLoading(true);
    await _authService.signOut();
    _firebaseUser = null;
    _userModel = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    _setLoading(false);
  }

  bool get isEmailVerified => _firebaseUser?.emailVerified ?? false;

  Future<bool> sendEmailVerification() async {
    try {
      await _firebaseUser?.sendEmailVerification();
      return true;
    } catch (e) {
      _errorMessage = 'Unable to send verification email.';
      return false;
    }
  }

  Future<void> checkEmailVerificationStatus() async {
    await _authService.reloadCurrentUser();
    _firebaseUser = _authService.currentUser;
    if (_firebaseUser != null && _firebaseUser!.emailVerified) {
      _userModel = await _authService.getCurrentUserProfile();
    }
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _status = AuthStatus.loading;
    }
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }


  String _mapAuthError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again shortly.';
      default:
        return exception.message ?? 'Authentication failed. Please try again.';
    }
  }
}
