import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/doctor_model.dart';
import '../services/firestore_service.dart';

class DoctorProvider extends ChangeNotifier {
  DoctorProvider({FirestoreService? firestoreService}) : _firestore = firestoreService ?? FirestoreService();

  final FirestoreService _firestore;

  List<DoctorModel> _doctors = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<DoctorModel>>? _sub;

  List<DoctorModel> get doctors => _doctors;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _doctors = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamDoctors();
          _sub = stream.listen((list) async {
            _doctors = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load doctors.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load doctors.';
          _setLoading(false);
        }
      }
    });
  }



  Future<void> addDoctor(DoctorModel doctor) async {
    _setLoading(true);
    try {
      await _firestore.saveDoctor(doctor);
    } catch (e) {
      _error = 'Unable to add doctor.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateDoctor(DoctorModel doctor) async {
    _setLoading(true);
    try {
      await _firestore.saveDoctor(doctor);
    } catch (e) {
      _error = 'Unable to update doctor.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteDoctor(String id) async {
    _setLoading(true);
    try {
      await _firestore.deleteDoctor(id);
    } catch (e) {
      _error = 'Unable to delete doctor.';
    } finally {
      _setLoading(false);
    }
  }

  Future<List<DoctorModel>> search(String keyword) => _firestore.searchDoctorsByName(keyword);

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
