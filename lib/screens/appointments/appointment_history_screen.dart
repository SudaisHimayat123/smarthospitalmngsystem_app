import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../prescriptions/add_prescription_screen.dart';
import '../../models/prescription_model.dart';

class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({super.key});

  @override
  State<AppointmentHistoryScreen> createState() => _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState extends State<AppointmentHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<AppointmentModel> _getByStatus(List<AppointmentModel> all, AppointmentStatus status) {
    return all.where((a) {
      final matchesStatus = a.status == status ||
          (status == AppointmentStatus.upcoming && a.status == AppointmentStatus.pending);
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          a.doctorName.toLowerCase().contains(q) ||
          a.reason.toLowerCase().contains(q) ||
          a.patientName.toLowerCase().contains(q);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  Future<void> _cancelAppointment(AppointmentModel appointment) async {
    final provider = context.read<AppointmentProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: Text(
            'Are you sure you want to cancel your appointment with ${appointment.doctorName} on ${appointment.formattedDate}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await provider.cancelAppointment(appointment.id);
      if (mounted) AppSnackbar.showSuccess(context, 'Appointment cancelled.');
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, 'Failed to cancel appointment.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (context, provider, _) {
        final appointments = provider.appointments;

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Appointments',
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
                Tab(text: 'Cancelled'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.appointmentBooking),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Book'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLg),
                child: SearchTextField(
                  hint: 'Search doctor, reason...',
                  onChanged: (val) => setState(() => _searchQuery = val),
                  onClear: () => setState(() => _searchQuery = ''),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildList(
                      _getByStatus(appointments, AppointmentStatus.upcoming),
                      provider.isLoading,
                      showCancel: true,
                    ),
                    _buildList(
                      _getByStatus(appointments, AppointmentStatus.completed),
                      provider.isLoading,
                    ),
                    _buildList(
                      _getByStatus(appointments, AppointmentStatus.cancelled),
                      provider.isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildList(List<AppointmentModel> appointments, bool isLoading, {bool showCancel = false}) {
    if (isLoading && appointments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (appointments.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => context.read<AppointmentProvider>().init(),
        child: ListView(
          children: [
            EmptyStateWidget(
              icon: Icons.event_busy_rounded,
              title: 'No Appointments Found',
              message: 'You have no appointments in this category.',
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => context.read<AppointmentProvider>().init(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
            AppSizes.paddingLg, 0, AppSizes.paddingLg, 100),
        itemCount: appointments.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
        itemBuilder: (context, index) {
          final appt = appointments[index];
          final userRole = context.read<AuthProvider>().userModel?.role;
          final isDoctor = userRole == UserRole.doctor;
          return AppointmentCard(
            appointment: appt,
            onTap: () => AppSnackbar.showInfo(context, 'Appointment with ${appt.doctorName}'),
            onCancel: showCancel && !isDoctor ? () => _cancelAppointment(appt) : null,
            onPrescribe: isDoctor ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddPrescriptionScreen(
                    initial: PrescriptionModel(
                      id: '',
                      appointmentId: appt.id,
                      patientId: appt.patientId,
                      doctorId: appt.doctorId,
                      patientName: appt.patientName,
                      doctorName: appt.doctorName,
                      doctorSpecialty: appt.doctorSpecialty,
                      issuedDate: DateTime.now(),
                      medicines: [],
                      generalInstructions: '',
                      diagnosis: '',
                    ),
                  ),
                ),
              );
            } : null,
          );
        },
      ),
    );
  }
}
