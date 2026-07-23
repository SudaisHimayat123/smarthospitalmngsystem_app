import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';
import '../services/firestore_service.dart';

class AppointmentProvider extends ChangeNotifier {
  AppointmentProvider({FirestoreService? firestore}) : _firestore = firestore ?? FirestoreService();

  final FirestoreService _firestore;

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription<List<AppointmentModel>>? _sub;

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      _sub?.cancel();
      if (user == null) {
        _appointments = [];
        notifyListeners();
      } else {
        _setLoading(true);
        try {
          final stream = _firestore.streamAppointments();
          _sub = stream.listen((list) {
            _appointments = list;
            _setLoading(false);
          }, onError: (e) {
            _error = 'Failed to load appointments.';
            _setLoading(false);
          });
        } catch (e) {
          _error = 'Failed to load appointments.';
          _setLoading(false);
        }
      }
    });
  }

  Future<void> bookAppointment(AppointmentModel appointment) async {
    _setLoading(true);
    try {
      await _firestore.saveAppointment(appointment);
    } catch (e) {
      _error = 'Unable to book appointment.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAppointment(AppointmentModel appointment) async {
    _setLoading(true);
    try {
      await _firestore.saveAppointment(appointment);
    } catch (e) {
      _error = 'Unable to update appointment.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cancelAppointment(String id) async {
    _setLoading(true);
    try {
      await _firestore.updateAppointmentStatus(id, AppointmentStatus.cancelled.name);
    } catch (e) {
      _error = 'Unable to cancel appointment.';
    } finally {
      _setLoading(false);
    }
  }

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
