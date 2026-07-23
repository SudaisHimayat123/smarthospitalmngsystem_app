import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hospitalmng_system/models/user_model.dart';
import 'package:hospitalmng_system/providers/auth_provider.dart' as app_auth;
import 'package:hospitalmng_system/services/auth_service.dart' as auth_service;

class FakeAuthService extends auth_service.AuthenticationService {
  @override
  Future<UserCredential> registerWithEmailAndPassword({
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
    throw FirebaseAuthException(code: 'network-request-failed', message: 'offline');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('register falls back to local storage when Firebase auth is unavailable', () async {
    SharedPreferences.setMockInitialValues({});

    final provider = app_auth.AuthProvider(authService: FakeAuthService());
    final success = await provider.registerWithEmailAndPassword(
      email: 'demo@example.com',
      password: 'password123',
      fullName: 'Demo User',
      phone: '123456789',
      role: UserRole.patient,
    );

    expect(success, isTrue);
    expect(provider.userModel?.email, 'demo@example.com');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('local_auth_current_user'), 'demo@example.com');
  });
}
