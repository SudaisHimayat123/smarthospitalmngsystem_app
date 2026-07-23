import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/doctor_model.dart';
import '../../models/patient_model.dart';
import '../../models/appointment_model.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/common_widgets.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final DoctorModel? preSelectedDoctor;

  const AppointmentBookingScreen({super.key, this.preSelectedDoctor});

  @override
  State<AppointmentBookingScreen> createState() => _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  DoctorModel? _selectedDoctor;
  PatientModel? _selectedPatient;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  AppointmentPriority _priority = AppointmentPriority.normal;
  bool _reminder = true;
  bool _isLoading = false;

  late List<PatientModel> _patients = [];
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _selectedDoctor = widget.preSelectedDoctor;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final patProv = context.read<PatientProvider>();
      _patients = patProv.patients;
      _selectedPatient ??= _patients.isNotEmpty ? _patients.first : null;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _handleBook() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedDate == null || _selectedTime == null) {
        AppSnackbar.showError(context, 'Please select date and time');
        return;
      }
      if (_selectedDoctor == null) {
        AppSnackbar.showError(context, 'Please select a doctor');
        return;
      }
      setState(() => _isLoading = true);

      try {
        final appointmentDateTime = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        final id = 'apt_${DateTime.now().millisecondsSinceEpoch}';

        final appointment = AppointmentModel(
          id: id,
          patientId: _selectedPatient?.id ?? '',
          patientName: _selectedPatient?.fullName ?? '',
          patientImageUrl: _selectedPatient?.imageUrl ?? '',
          doctorId: _selectedDoctor!.id,
          doctorName: _selectedDoctor!.fullName,
          doctorSpecialty: _selectedDoctor!.specialty,
          doctorImageUrl: _selectedDoctor!.imageUrl,
          appointmentDate: appointmentDateTime,
          appointmentTime: _selectedTime!.format(context),
          reason: _reasonController.text.trim(),
          status: AppointmentStatus.upcoming,
          priority: _priority,
          reminderSet: _reminder,
          notes: null,
          createdAt: DateTime.now(),
        );

        await context.read<AppointmentProvider>().bookAppointment(appointment);

        if (!mounted) return;

        AppDialog.showSuccess(
          context: context,
          title: 'Booking Confirmed',
          message: 'Your appointment with Dr. ${_selectedDoctor!.lastName} has been booked successfully.',
          onDone: () => Navigator.pop(context, true),
        );
      } catch (e) {
        AppSnackbar.showError(context, 'Failed to book appointment. Please try again.');
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Book Appointment'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Selection
              const SectionHeader(title: 'Select Doctor'),
              const SizedBox(height: AppSizes.sm),
              Consumer<DoctorProvider>(builder: (context, prov, _) {
                final docs = prov.doctors.where((d) => d.isAvailable).toList();
                return AppDropdownField<DoctorModel>(
                  label: 'Doctor',
                  value: _selectedDoctor ?? (widget.preSelectedDoctor ?? (docs.isNotEmpty ? docs.first : null)),
                  items: docs.map((doc) => DropdownMenuItem(value: doc, child: Text(doc.fullName))).toList(),
                  onChanged: (val) => setState(() => _selectedDoctor = val),
                  validator: (val) => val == null ? 'Required' : null,
                );
              }),
              const SizedBox(height: AppSizes.xl),

              Consumer<AuthProvider>(builder: (context, authProv, _) {
                final userRole = authProv.userModel?.role;
                if (userRole == UserRole.patient) {
                   return Consumer<PatientProvider>(builder: (context, patProv, _) {
                     final pats = patProv.patients;
                     if (pats.isNotEmpty && _selectedPatient == null) {
                       WidgetsBinding.instance.addPostFrameCallback((_) {
                         if (mounted) setState(() => _selectedPatient = pats.first);
                       });
                     }
                     return AppTextField(
                       controller: TextEditingController(text: _selectedPatient?.fullName ?? authProv.userModel?.fullName ?? 'Patient'),
                       label: 'Patient',
                       enabled: false,
                     );
                   });
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Select Patient'),
                    const SizedBox(height: AppSizes.sm),
                    Consumer<PatientProvider>(builder: (context, prov, _) {
                      final pats = prov.patients;
                      if (pats.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(AppSizes.paddingMd),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: Theme.of(context).colorScheme.onSecondaryContainer),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: Text(
                                  'No registered patients found. Please register a patient first before booking an appointment.',
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return AppDropdownField<PatientModel>(
                        label: 'Patient',
                        value: _selectedPatient ?? (pats.isNotEmpty ? pats.first : null),
                        items: pats.map((p) => DropdownMenuItem(value: p, child: Text(p.fullName))).toList(),
                        onChanged: (val) => setState(() => _selectedPatient = val),
                        validator: (val) => val == null ? 'Required' : null,
                      );
                    }),
                    const SizedBox(height: AppSizes.xl),
                  ],
                );
              }),

              // Date & Time
              const SectionHeader(title: 'Schedule'),
              const SizedBox(height: AppSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickDate,
                      child: _buildPickerContainer(
                        icon: Icons.calendar_today_outlined,
                        text: _selectedDate != null ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}' : 'Select Date',
                        hasValue: _selectedDate != null,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickTime,
                      child: _buildPickerContainer(
                        icon: Icons.access_time_outlined,
                        text: _selectedTime != null ? _selectedTime!.format(context) : 'Select Time',
                        hasValue: _selectedTime != null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl),

              // Reason
              const SectionHeader(title: 'Reason for Visit'),
              const SizedBox(height: AppSizes.sm),
              AppTextField(
                controller: _reasonController,
                label: 'Reason (Optional)',
                hint: 'e.g., Routine checkup, Fever',
                maxLines: 3,
              ),
              const SizedBox(height: AppSizes.xl),

              // Priority
              const SectionHeader(title: 'Priority'),
              RadioGroup<AppointmentPriority>(
                groupValue: _priority,
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
                },
                child: Row(
                  children: [
                    Expanded(child: RadioListTile<AppointmentPriority>(title: const Text('Normal'), value: AppointmentPriority.normal, contentPadding: EdgeInsets.zero)),
                    Expanded(child: RadioListTile<AppointmentPriority>(title: const Text('Urgent'), value: AppointmentPriority.urgent, contentPadding: EdgeInsets.zero)),
                    Expanded(child: RadioListTile<AppointmentPriority>(title: const Text('Emergency'), value: AppointmentPriority.emergency, contentPadding: EdgeInsets.zero)),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.md),

              // Reminder
              SwitchListTile(
                title: const Text('Set Reminder'),
                subtitle: const Text('Get notified 1 hour before'),
                value: _reminder,
                onChanged: (val) => setState(() => _reminder = val),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSizes.xxl),
            ],
          ),
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: AppColors.cardShadow),
        child: PrimaryButton(
          label: 'Confirm Appointment',
          isLoading: _isLoading,
          onPressed: _handleBook,
        ),
      ),
    );
  }

  Widget _buildPickerContainer({required IconData icon, required String text, required bool hasValue}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).inputDecorationTheme.fillColor,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: hasValue ? Theme.of(context).colorScheme.onSurface : AppColors.textSecondary,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
