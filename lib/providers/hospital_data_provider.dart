import 'package:flutter/foundation.dart';
import 'dart:async';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../models/notification_model.dart';
import '../models/patient_model.dart';
import '../models/prescription_model.dart';
import '../models/report_model.dart';
import '../services/firestore_service.dart';

class HospitalDataProvider extends ChangeNotifier {
  HospitalDataProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<DoctorModel> _doctors = [];
  List<PatientModel> _patients = [];
  List<AppointmentModel> _appointments = [];
  List<PrescriptionModel> _prescriptions = [];
  List<ReportModel> _reports = [];
  List<NotificationModel> _notifications = [];

  StreamSubscription<List<DoctorModel>>? _doctorsSub;
  StreamSubscription<List<PatientModel>>? _patientsSub;
  StreamSubscription<List<AppointmentModel>>? _appointmentsSub;
  StreamSubscription<List<PrescriptionModel>>? _prescriptionsSub;
  StreamSubscription<List<ReportModel>>? _reportsSub;
  StreamSubscription<List<NotificationModel>>? _notificationsSub;

  List<DoctorModel> get doctors => _doctors;
  List<PatientModel> get patients => _patients;
  List<AppointmentModel> get appointments => _appointments;
  List<PrescriptionModel> get prescriptions => _prescriptions;
  List<ReportModel> get reports => _reports;
  List<NotificationModel> get notifications => _notifications;

  Future<void> loadAll() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      // Use streams for real-time updates but await first value for initial load
      final doctorsStream = _firestoreService.streamDoctors();
      final patientsStream = _firestoreService.streamPatients();
      final appointmentsStream = _firestoreService.streamAppointments();
      final prescriptionsStream = _firestoreService.streamPrescriptions();
      final reportsStream = _firestoreService.streamReports();
      final notificationsStream = _firestoreService.streamNotifications();

      _doctors = await doctorsStream.first;
      _patients = await patientsStream.first;
      _appointments = await appointmentsStream.first;
      _prescriptions = await prescriptionsStream.first;
      _reports = await reportsStream.first;
      _notifications = await notificationsStream.first;

      // Subscribe to streams for live updates
      _doctorsSub = doctorsStream.listen((list) {
        _doctors = list;
        notifyListeners();
      });

      _patientsSub = patientsStream.listen((list) {
        _patients = list;
        notifyListeners();
      });

      _appointmentsSub = appointmentsStream.listen((list) {
        _appointments = list;
        notifyListeners();
      });

      _prescriptionsSub = prescriptionsStream.listen((list) {
        _prescriptions = list;
        notifyListeners();
      });

      _reportsSub = reportsStream.listen((list) {
        _reports = list;
        notifyListeners();
      });

      _notificationsSub = notificationsStream.listen((list) {
        _notifications = list;
        notifyListeners();
      });
    } catch (e) {
      _errorMessage = 'Unable to load hospital data.';
    } finally {
      _setLoading(false);
    }
  }

  @override
  void dispose() {
    _doctorsSub?.cancel();
    _patientsSub?.cancel();
    _appointmentsSub?.cancel();
    _prescriptionsSub?.cancel();
    _reportsSub?.cancel();
    _notificationsSub?.cancel();
    super.dispose();
  }

  // Stream-based loading is handled in `loadAll`.

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
