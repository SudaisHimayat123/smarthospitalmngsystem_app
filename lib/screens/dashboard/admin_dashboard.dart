import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/prescription_provider.dart';
import '../../providers/report_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/app_drawer.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _currentIndex = 0;

  void _onNavTapped(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, AppRoutes.doctors);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.patients);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.appointmentHistory);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.reports);
        break;
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final doctorProv = context.watch<DoctorProvider>();
    final patientProv = context.watch<PatientProvider>();
    final appointmentProv = context.watch<AppointmentProvider>();
    final prescriptionProv = context.watch<PrescriptionProvider>();
    final reportProv = context.watch<ReportProvider>();

    return Scaffold(
      drawer: const RoleBasedDrawer(),
      appBar: GradientAppBar(
        title: _greeting(),
        subtitle: 'Administrator',
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('System Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSizes.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSizes.md,
                mainAxisSpacing: AppSizes.md,
                children: [
                  StatsCard(
                    label: 'Total\nDoctors',
                    value: '${doctorProv.doctors.length}',
                    icon: Icons.medical_services_rounded,
                    color: AppColors.primary,
                  ),
                  StatsCard(
                    label: 'Total\nPatients',
                    value: '${patientProv.patients.length}',
                    icon: Icons.people_rounded,
                    color: AppColors.secondary,
                  ),
                  StatsCard(
                    label: 'Total\nAppointments',
                    value: '${appointmentProv.appointments.length}',
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.warning,
                  ),
                  StatsCard(
                    label: 'Total\nPrescriptions',
                    value: '${prescriptionProv.prescriptions.length}',
                    icon: Icons.medication_rounded,
                    color: AppColors.error,
                  ),
                  StatsCard(
                    label: 'Total\nReports',
                    value: '${reportProv.reports.length}',
                    icon: Icons.assessment_rounded,
                    color: AppColors.success,
                  ),
                  StatsCard(
                    label: 'Total\nNotifications',
                    value: 'N/A', // Usually from notifications provider
                    icon: Icons.notifications_rounded,
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.medical_services_rounded), label: 'Doctors'),
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Patients'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Appointments'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment_rounded), label: 'Reports'),
        ],
      ),
    );
  }
}
