import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/appointment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/prescription_provider.dart';
import '../../providers/report_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/app_drawer.dart';

class PatientDashboard extends StatefulWidget {
  const PatientDashboard({super.key});

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  int _currentIndex = 0;

  void _onNavTapped(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, AppRoutes.doctors);
        break;
      case 2:
        Navigator.pushNamed(context, AppRoutes.appointmentHistory);
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.reports);
        break;
      case 4:
        Navigator.pushNamed(context, AppRoutes.profile);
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
    final user = context.watch<AuthProvider>().userModel;
    final appointmentProv = context.watch<AppointmentProvider>();
    final prescriptionProv = context.watch<PrescriptionProvider>();
    final reportProv = context.watch<ReportProvider>();

    final myUpcoming = appointmentProv.appointments
        .where((a) => a.patientId == user?.id && a.status == AppointmentStatus.upcoming)
        .toList();
    
    final myPrescriptions = prescriptionProv.prescriptions
        .where((p) => p.patientId == user?.id)
        .toList();
        
    final myReports = reportProv.reports
        .where((r) => r.patientId == user?.id)
        .toList();

    return Scaffold(
      drawer: const RoleBasedDrawer(),
      appBar: GradientAppBar(
        title: _greeting(),
        subtitle: user?.firstName ?? 'Patient',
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
              Text('My Overview', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSizes.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSizes.md,
                mainAxisSpacing: AppSizes.md,
                children: [
                  StatsCard(
                    label: 'Upcoming\nAppointments',
                    value: '${myUpcoming.length}',
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.primary,
                  ),
                  StatsCard(
                    label: 'Active\nPrescriptions',
                    value: '${myPrescriptions.length}',
                    icon: Icons.medication_rounded,
                    color: AppColors.secondary,
                  ),
                  StatsCard(
                    label: 'Medical\nReports',
                    value: '${myReports.length}',
                    icon: Icons.assessment_rounded,
                    color: AppColors.success,
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl),
              Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppSizes.md),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppSizes.sm,
                mainAxisSpacing: AppSizes.sm,
                children: [
                  QuickActionCard(
                    label: 'Book Appt',
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.primary,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.appointmentBooking),
                  ),
                  QuickActionCard(
                    label: 'Prescriptions',
                    icon: Icons.medication_rounded,
                    color: AppColors.secondary,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.prescriptions),
                  ),
                  QuickActionCard(
                    label: 'Reports',
                    icon: Icons.assessment_rounded,
                    color: AppColors.success,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
                  ),
                  QuickActionCard(
                    label: 'Notifications',
                    icon: Icons.notifications_active_rounded,
                    color: AppColors.warning,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl),
              SectionHeader(
                title: 'Upcoming Appointment',
                actionLabel: 'View All',
                onActionTap: () => Navigator.pushNamed(context, AppRoutes.appointmentHistory),
              ),
              const SizedBox(height: AppSizes.md),
              myUpcoming.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.calendar_today_outlined,
                      title: 'No Upcoming Appointments',
                      message: 'Book your first appointment now.',
                    )
                  : UpcomingAppointmentCard(
                      appointment: myUpcoming.first,
                      onTap: () {},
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
          BottomNavigationBarItem(icon: Icon(Icons.people_rounded), label: 'Doctors'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Appointments'),
          BottomNavigationBarItem(icon: Icon(Icons.assessment_rounded), label: 'Reports'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.appointmentBooking),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
