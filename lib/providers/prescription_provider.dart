import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/prescription_model.dart';
import '../services/firestore_service.dart';

class PrescriptionProvider extends ChangeNotifier {
  PrescriptionProvider({FirestoreService? firestore}) : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  List<PrescriptionModel> _prescriptions = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<PrescriptionModel>>? _sub;

  List<PrescriptionModel> get prescriptions => _prescriptions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _prescriptions = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamPrescriptions();
          _sub = stream.listen((list) {
            _prescriptions = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load prescriptions.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load prescriptions.';
          _setLoading(false);
        }
      }
    });
  }

  Future<void> addPrescription(PrescriptionModel p) async {
    _setLoading(true);
    try {
      // Ensure we have a non-empty ID
      final toSave = p.id.isEmpty
          ? PrescriptionModel(
              id: 'pr_${DateTime.now().millisecondsSinceEpoch}',
              appointmentId: p.appointmentId,
              patientId: p.patientId,
              patientName: p.patientName,
              doctorId: p.doctorId,
              doctorName: p.doctorName,
              doctorSpecialty: p.doctorSpecialty,
              medicines: p.medicines,
              diagnosis: p.diagnosis,
              generalInstructions: p.generalInstructions,
              followUpDate: p.followUpDate,
              issuedDate: p.issuedDate,
            )
          : p;
      await _firestore.savePrescription(toSave);
    } catch (e) {
      _error = 'Unable to add prescription: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePrescription(PrescriptionModel p) async {
    _setLoading(true);
    try {
      await _firestore.savePrescription(p);
    } catch (e) {
      _error = 'Unable to update prescription.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deletePrescription(String id) async {
    _setLoading(true);
    try {
      await _firestore.deletePrescription(id);
    } catch (e) {
      _error = 'Unable to delete prescription.';
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
