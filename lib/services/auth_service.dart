import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/doctor_model.dart';
import 'firestore_service.dart';

class AuthenticationService {
  AuthenticationService({FirebaseAuth? firebaseAuth, FirestoreService? firestoreService})
      : _firebaseAuth = firebaseAuth,
        _firestoreService = firestoreService;

  final FirebaseAuth? _firebaseAuth;
  final FirestoreService? _firestoreService;

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;
  FirestoreService get _firestore => _firestoreService ?? FirestoreService();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> initializePersistence() async {
    if (kIsWeb) {
      await _auth.setPersistence(Persistence.LOCAL);
      return;
    }

    await _auth.setPersistence(Persistence.LOCAL);
  }

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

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
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'unknown',
        message: 'Unable to create account right now.',
      );
    }

    final userModel = UserModel(
      id: user.uid,
      fullName: fullName.trim(),
      email: user.email ?? email.trim(),
      phone: phone.trim(),
      role: role,
      dateOfBirth: dateOfBirth,
      gender: gender,
      bloodGroup: bloodGroup,
      address: address,
      createdAt: DateTime.now(),
    );

    await _firestore.saveUserProfile(userModel);

    if (role == UserRole.patient) {
      final patientModel = PatientModel(
        id: user.uid,
        fullName: fullName.trim(),
        email: user.email ?? email.trim(),
        phone: phone.trim(),
        imageUrl: '',
        dateOfBirth: dateOfBirth ?? '',
        gender: gender ?? '',
        bloodGroup: bloodGroup ?? '',
        address: address ?? '',
        allergies: [],
        currentMedications: [],
        medicalHistory: [],
        emergencyContactName: '',
        emergencyContactPhone: '',
        registeredAt: DateTime.now(),
        isActive: true,
      );
      await _firestore.savePatient(patientModel);
    } else if (role == UserRole.doctor) {
      final doctorModel = DoctorModel(
        id: user.uid,
        fullName: fullName.trim(),
        specialty: 'General Practitioner', // Default specialty
        department: 'General',
        imageUrl: '',
        biography: '',
        qualifications: [],
        experienceYears: 0,
        rating: 0.0,
        totalRatings: 0,
        totalPatients: 0,
        hospital: 'Default Hospital',
        availableDays: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        consultationStartTime: '09:00 AM',
        consultationEndTime: '05:00 PM',
        consultationFee: 1000,
        isAvailable: true,
        email: user.email ?? email.trim(),
        phone: phone.trim(),
        gender: gender,
        reviews: [],
        createdAt: DateTime.now(),
      );
      await _firestore.saveDoctor(doctorModel);
    }

    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }

    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final uid = currentUser?.uid;
    if (uid == null) {
      return null;
    }

    return _firestore.getUserProfile(uid);
  }

  Future<void> updateProfile(UserModel userModel) async {
    await _firestore.saveUserProfile(userModel);
  }
}
