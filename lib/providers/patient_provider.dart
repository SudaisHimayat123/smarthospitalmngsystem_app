import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/patient_model.dart';
import '../services/firestore_service.dart';

class PatientProvider extends ChangeNotifier {
  PatientProvider({FirestoreService? firestoreService}) : _firestore = firestoreService ?? FirestoreService();

  final FirestoreService _firestore;

  List<PatientModel> _patients = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<PatientModel>>? _sub;

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _patients = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamPatients();
          _sub = stream.listen((list) {
            _patients = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load patients.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load patients.';
          _setLoading(false);
        }
      }
    });
  }

  Future<void> addPatient(PatientModel patient) async {
    _setLoading(true);
    try {
      await _firestore.savePatient(patient);
    } catch (e) {
      _error = 'Unable to add patient.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePatient(PatientModel patient) async {
    _setLoading(true);
    try {
      await _firestore.savePatient(patient);
    } catch (e) {
      _error = 'Unable to update patient.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deletePatient(String id) async {
    _setLoading(true);
    try {
      await _firestore.deletePatient(id);
    } catch (e) {
      _error = 'Unable to delete patient.';
    } finally {
      _setLoading(false);
    }
  }

  Future<List<PatientModel>> search(String keyword) => _firestore.searchPatientsByName(keyword);

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
