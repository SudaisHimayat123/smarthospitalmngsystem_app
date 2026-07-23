import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../models/notification_model.dart';
import '../models/patient_model.dart';
import '../models/prescription_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');
  CollectionReference<Map<String, dynamic>> get _doctorsCollection =>
      _firestore.collection('doctors');
  CollectionReference<Map<String, dynamic>> get _patientsCollection =>
      _firestore.collection('patients');
  CollectionReference<Map<String, dynamic>> get _appointmentsCollection =>
      _firestore.collection('appointments');
  CollectionReference<Map<String, dynamic>> get _prescriptionsCollection =>
      _firestore.collection('prescriptions');
  CollectionReference<Map<String, dynamic>> get _reportsCollection =>
      _firestore.collection('reports');
  CollectionReference<Map<String, dynamic>> get _notificationsCollection =>
      _firestore.collection('notifications');

  Future<void> saveUserProfile(UserModel userModel) async {
    await _usersCollection.doc(userModel.id).set(userModel.toMap(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile(String userId) async {
    final snapshot = await _usersCollection.doc(userId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }

    return UserModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<UserModel?> streamUserProfile(String userId) {
    return _usersCollection.doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return UserModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
    });
  }

  Future<void> saveDoctor(DoctorModel doctor) async {
    await _doctorsCollection.doc(doctor.id).set(doctor.toMap(), SetOptions(merge: true));
  }

  Future<DoctorModel?> getDoctor(String doctorId) async {
    final snapshot = await _doctorsCollection.doc(doctorId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return DoctorModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<DoctorModel>> streamDoctors() {
    return _doctorsCollection.orderBy('fullName').snapshots().map((snapshot) {
      debugPrint('DEBUG: streamDoctors query. Docs: ${snapshot.docs.length}');
      return snapshot.docs
        .map((doc) => DoctorModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  Future<void> savePatient(PatientModel patient) async {
    await _patientsCollection.doc(patient.id).set(patient.toMap(), SetOptions(merge: true));
  }

  Future<PatientModel?> getPatient(String patientId) async {
    final snapshot = await _patientsCollection.doc(patientId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return PatientModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<PatientModel>> streamPatients() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { yield []; return; }
    final profile = await getUserProfile(user.uid);
    if (profile == null) { yield []; return; }

    Query<Map<String, dynamic>> query = _patientsCollection.orderBy('fullName');
    
    if (profile.role == UserRole.patient) {
      query = query.where('id', isEqualTo: user.uid);
    }

    yield* query.snapshots().map((snapshot) {
      debugPrint('DEBUG: streamPatients query. UID: ${user.uid}, Role: ${profile.role.name}, Docs: ${snapshot.docs.length}');
      if (snapshot.docs.isEmpty) {
        debugPrint('DEBUG: streamPatients returned 0 documents. Collection missing or no matching patient.');
      }
      return snapshot.docs
        .map((doc) => PatientModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  Future<void> saveAppointment(AppointmentModel appointment) async {
    await _appointmentsCollection.doc(appointment.id).set(appointment.toMap(), SetOptions(merge: true));
  }

  Future<AppointmentModel?> getAppointment(String appointmentId) async {
    final snapshot = await _appointmentsCollection.doc(appointmentId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return AppointmentModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<AppointmentModel>> streamAppointments() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { yield []; return; }
    final profile = await getUserProfile(user.uid);
    if (profile == null) { yield []; return; }

    Query<Map<String, dynamic>> query = _appointmentsCollection.orderBy('appointmentDate');
    
    if (profile.role == UserRole.patient) {
      query = query.where('patientId', isEqualTo: user.uid);
    } else if (profile.role == UserRole.doctor) {
      query = query.where('doctorId', isEqualTo: user.uid);
    }

    yield* query.snapshots().map((snapshot) {
      debugPrint('DEBUG: streamAppointments query. UID: ${user.uid}, Role: ${profile.role.name}, Docs: ${snapshot.docs.length}');
      if (snapshot.docs.isEmpty) {
        debugPrint('DEBUG: streamAppointments returned 0 documents.');
      }
      return snapshot.docs
        .map((doc) => AppointmentModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  Future<void> savePrescription(PrescriptionModel prescription) async {
    await _prescriptionsCollection.doc(prescription.id).set(prescription.toMap(), SetOptions(merge: true));
  }

  Future<PrescriptionModel?> getPrescription(String prescriptionId) async {
    final snapshot = await _prescriptionsCollection.doc(prescriptionId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return PrescriptionModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<PrescriptionModel>> streamPrescriptions() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { yield []; return; }
    final profile = await getUserProfile(user.uid);
    if (profile == null) { yield []; return; }

    Query<Map<String, dynamic>> query = _prescriptionsCollection.orderBy('issuedDate');
    
    if (profile.role == UserRole.patient) {
      query = query.where('patientId', isEqualTo: user.uid);
    } else if (profile.role == UserRole.doctor) {
      query = query.where('doctorId', isEqualTo: user.uid);
    }

    yield* query.snapshots().map((snapshot) {
      debugPrint('DEBUG: streamPrescriptions query. UID: ${user.uid}, Role: ${profile.role.name}, Docs: ${snapshot.docs.length}');
      return snapshot.docs
        .map((doc) => PrescriptionModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  Future<void> saveReport(ReportModel report) async {
    await _reportsCollection.doc(report.id).set(report.toMap(), SetOptions(merge: true));
  }

  Future<ReportModel?> getReport(String reportId) async {
    final snapshot = await _reportsCollection.doc(reportId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return ReportModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<ReportModel>> streamReports() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { yield []; return; }
    final profile = await getUserProfile(user.uid);
    if (profile == null) { yield []; return; }

    Query<Map<String, dynamic>> query = _reportsCollection.orderBy('uploadDate');
    
    if (profile.role == UserRole.patient) {
      query = query.where('patientId', isEqualTo: user.uid);
    } else if (profile.role == UserRole.doctor) {
      query = query.where('doctorId', isEqualTo: user.uid);
    }

    yield* query.snapshots().map((snapshot) {
      debugPrint('DEBUG: streamReports query. UID: ${user.uid}, Role: ${profile.role.name}, Docs: ${snapshot.docs.length}');
      return snapshot.docs
        .map((doc) => ReportModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  Future<void> saveNotification(NotificationModel notification) async {
    await _notificationsCollection.doc(notification.id).set(notification.toMap(), SetOptions(merge: true));
  }

  Future<NotificationModel?> getNotification(String notificationId) async {
    final snapshot = await _notificationsCollection.doc(notificationId).get();
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return NotificationModel.fromMap({'id': snapshot.id, ...snapshot.data()!});
  }

  Stream<List<NotificationModel>> streamNotifications() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { yield []; return; }
    final profile = await getUserProfile(user.uid);
    if (profile == null) { yield []; return; }

    Query<Map<String, dynamic>> query = _notificationsCollection.orderBy('createdAt');
    
    if (profile.role == UserRole.patient || profile.role == UserRole.doctor) {
      query = query.where('userId', isEqualTo: user.uid);
    }

    yield* query.snapshots().map((snapshot) {
      debugPrint('DEBUG: streamNotifications query. UID: ${user.uid}, Role: ${profile.role.name}, Docs: ${snapshot.docs.length}');
      return snapshot.docs
        .map((doc) => NotificationModel.fromMap({'id': doc.id, ...doc.data()}))
        .toList();
    });
  }

  // --- Delete operations
  Future<void> deleteDoctor(String doctorId) async {
    await _doctorsCollection.doc(doctorId).delete();
  }

  Future<void> deletePatient(String patientId) async {
    await _patientsCollection.doc(patientId).delete();
  }

  Future<void> deleteAppointment(String appointmentId) async {
    await _appointmentsCollection.doc(appointmentId).delete();
  }

  Future<void> deletePrescription(String prescriptionId) async {
    await _prescriptionsCollection.doc(prescriptionId).delete();
  }

  Future<void> deleteReport(String reportId) async {
    await _reportsCollection.doc(reportId).delete();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _notificationsCollection.doc(notificationId).delete();
  }

  // --- Search helpers (basic case-insensitive prefix search)
  Future<List<DoctorModel>> searchDoctorsByName(String keyword) async {
    if (keyword.trim().isEmpty) return [];
    final q = keyword.trim();
    final snapshot = await _doctorsCollection.orderBy('fullName').startAt([q]).endAt(['$q\uf8ff']).get();
    return snapshot.docs.map((d) => DoctorModel.fromMap({'id': d.id, ...d.data()})).toList();
  }

  Future<List<PatientModel>> searchPatientsByName(String keyword) async {
    if (keyword.trim().isEmpty) return [];
    final q = keyword.trim();
    final snapshot = await _patientsCollection.orderBy('fullName').startAt([q]).endAt(['$q\uf8ff']).get();
    return snapshot.docs.map((d) => PatientModel.fromMap({'id': d.id, ...d.data()})).toList();
  }

  // --- Appointment status updates
  Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    await _appointmentsCollection.doc(appointmentId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> changeAppointmentStatus(String appointmentId, AppointmentModel? appointment, String status) async {
    // convenience wrapper if appointment data is available
    await updateAppointmentStatus(appointmentId, status);
  }

  // --- Notifications helpers
  Future<void> markNotificationRead(String notificationId) async {
    await _notificationsCollection.doc(notificationId).update({
      'isRead': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
