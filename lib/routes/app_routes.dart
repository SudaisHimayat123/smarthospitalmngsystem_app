/// App Route Constants
/// All named route strings defined as constants to avoid typos and enable IDE refactoring.
library;

class AppRoutes {
  AppRoutes._();

  // ─── Core ─────────────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String welcome = '/welcome';

  // ─── Auth ─────────────────────────────────────────────────────────────────
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  // ─── Main App ─────────────────────────────────────────────────────────────
  static const String dashboard = '/dashboard';

  // ─── Doctors ──────────────────────────────────────────────────────────────
  static const String doctors = '/doctors';
  static const String doctorDetail = '/doctor-detail';
  static const String addEditDoctor = '/add-edit-doctor';

  // ─── Patients ─────────────────────────────────────────────────────────────
  static const String patients = '/patients';
  static const String addPatient = '/add-patient';
  static const String editProfile = '/edit-profile';

  // ─── Appointments ─────────────────────────────────────────────────────────
  static const String appointmentBooking = '/appointment-booking';
  static const String appointmentHistory = '/appointment-history';

  // ─── Medical ──────────────────────────────────────────────────────────────
  static const String prescriptions = '/prescriptions';
  static const String reports = '/reports';

  // ─── User ─────────────────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';

  // ─── Info ─────────────────────────────────────────────────────────────────
  static const String about = '/about';
  static const String contact = '/contact';

  // ─── Error ────────────────────────────────────────────────────────────────
  static const String notFound = '/404';
}
