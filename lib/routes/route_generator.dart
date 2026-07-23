/// Route Generator
/// Central routing hub with slide transition animations for all screens.
library;

import 'package:flutter/material.dart';
import '../routes/app_routes.dart';
import '../models/doctor_model.dart';
import '../models/user_model.dart';
import '../widgets/role_protected_route.dart';

// ─── Screen Imports ───────────────────────────────────────────────────────────
import '../screens/splash/splash_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/doctors/doctor_list_screen.dart';
import '../screens/doctors/doctor_detail_screen.dart';
import '../screens/doctors/add_edit_doctor_screen.dart';
import '../screens/patients/add_patient_screen.dart';
import '../screens/patients/patient_management_screen.dart';
import '../screens/appointments/appointment_booking_screen.dart';
import '../screens/appointments/appointment_history_screen.dart';
import '../screens/prescriptions/prescription_screen.dart';
import '../screens/reports/medical_reports_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/about/about_screen.dart';
import '../screens/contact/contact_screen.dart';
import '../screens/error/not_found_screen.dart';

class RouteGenerator {
  RouteGenerator._();

  /// Generates the route with a custom slide transition animation.
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      // ─── Core ─────────────────────────────────────────────────────────────
      case AppRoutes.splash:
        return _fadeRoute(const SplashScreen(), settings);

      case AppRoutes.welcome:
        return _slideRoute(const WelcomeScreen(), settings);

      // ─── Auth ─────────────────────────────────────────────────────────────
      case AppRoutes.login:
        return _slideRoute(const LoginScreen(), settings);

      case AppRoutes.register:
        return _slideRoute(const RegisterScreen(), settings);

      case AppRoutes.forgotPassword:
        return _slideRoute(const ForgotPasswordScreen(), settings);

      // ─── Main App ─────────────────────────────────────────────────────────
      case AppRoutes.dashboard:
        return _fadeRoute(const DashboardScreen(), settings);

      // ─── Doctors ──────────────────────────────────────────────────────────
      case AppRoutes.doctors:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const DoctorListScreen(),
          ),
          settings,
        );

      case AppRoutes.doctorDetail:
        // Expects a DoctorModel argument passed via Navigator
        final doctor = settings.arguments as DoctorModel;
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: DoctorDetailScreen(doctor: doctor),
          ),
          settings,
        );

      case AppRoutes.addEditDoctor:
        final doctor = settings.arguments as DoctorModel?;
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.admin],
            child: AddEditDoctorScreen(doctor: doctor),
          ),
          settings,
        );

      // ─── Patients ─────────────────────────────────────────────────────────
      case AppRoutes.patients:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.doctor, UserRole.admin],
            child: const PatientManagementScreen(),
          ),
          settings,
        );

      case AppRoutes.addPatient:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.admin],
            child: const AddPatientScreen(),
          ),
          settings,
        );

      case AppRoutes.editProfile:
        return _slideRoute(const EditProfileScreen(), settings);

      // ─── Appointments ─────────────────────────────────────────────────────
      case AppRoutes.appointmentBooking:
        // Optional: pre-selected doctor passed as argument
        final doctor = settings.arguments as DoctorModel?;
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient],
            child: AppointmentBookingScreen(preSelectedDoctor: doctor),
          ),
          settings,
        );

      case AppRoutes.appointmentHistory:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const AppointmentHistoryScreen(),
          ),
          settings,
        );

      // ─── Medical ──────────────────────────────────────────────────────────
      case AppRoutes.prescriptions:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const PrescriptionScreen(),
          ),
          settings,
        );

      case AppRoutes.reports:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const MedicalReportsScreen(),
          ),
          settings,
        );

      // ─── User ─────────────────────────────────────────────────────────────
      case AppRoutes.notifications:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const NotificationsScreen(),
          ),
          settings,
        );

      case AppRoutes.profile:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.patient, UserRole.doctor, UserRole.admin],
            child: const ProfileScreen(),
          ),
          settings,
        );

      case AppRoutes.settings:
        return _slideRoute(
          RoleProtectedRoute(
            allowedRoles: const [UserRole.admin],
            child: const SettingsScreen(),
          ),
          settings,
        );

      // ─── Info ─────────────────────────────────────────────────────────────
      case AppRoutes.about:
        return _slideRoute(const AboutScreen(), settings);

      case AppRoutes.contact:
        return _slideRoute(const ContactScreen(), settings);

      // ─── Fallback ─────────────────────────────────────────────────────────
      default:
        return _slideRoute(const NotFoundScreen(), settings);
    }
  }

  // ─── Transition Builders ──────────────────────────────────────────────────

  /// Slide-from-right transition (standard page push)
  static PageRoute<dynamic> _slideRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        final fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
    );
  }

  /// Fade transition (for splash → welcome, login → dashboard)
  static PageRoute<dynamic> _fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }
}
