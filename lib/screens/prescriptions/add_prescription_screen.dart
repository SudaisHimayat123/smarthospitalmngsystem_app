import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/prescription_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/prescription_provider.dart';
import '../../providers/patient_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class AddPrescriptionScreen extends StatefulWidget {
  final PrescriptionModel? initial;
  const AddPrescriptionScreen({super.key, this.initial});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _diagnosis = TextEditingController();
  final _instructions = TextEditingController();
  String? _patientId;
  String? _patientName;
  final _medName = TextEditingController();
  final _medDosage = TextEditingController();
  final _medFreq = TextEditingController();
  final _medDuration = TextEditingController();
  bool _isLoading = false;

  // Whether the patient was pre-filled from appointment (no need for dropdown)
  bool get _isPreFilled => widget.initial?.patientId.isNotEmpty == true;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      final p = widget.initial!;
      _patientId = p.patientId.isNotEmpty ? p.patientId : null;
      _patientName = p.patientName;
      _diagnosis.text = p.diagnosis;
      _instructions.text = p.generalInstructions;
      if (p.medicines.isNotEmpty) {
        final m = p.medicines.first;
        _medName.text = m.name;
        _medDosage.text = m.dosage;
        _medFreq.text = m.frequency;
        _medDuration.text = m.duration;
      }
    }
  }

  @override
  void dispose() {
    _diagnosis.dispose();
    _instructions.dispose();
    _medName.dispose();
    _medDosage.dispose();
    _medFreq.dispose();
    _medDuration.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_patientId == null || _patientId!.isEmpty) {
      return AppSnackbar.showError(context, 'Please select a patient');
    }
    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.userModel;

    try {
      final id = (widget.initial?.id.isNotEmpty == true && widget.initial?.id != '')
          ? widget.initial!.id
          : 'pr_${DateTime.now().millisecondsSinceEpoch}';

      final med = MedicineItem(
        name: _medName.text.trim(),
        dosage: _medDosage.text.trim(),
        frequency: _medFreq.text.trim(),
        duration: _medDuration.text.trim(),
      );

      // Use pre-filled doctor info or fallback to current user
      final doctorId = (widget.initial?.doctorId.isNotEmpty == true)
          ? widget.initial!.doctorId
          : (currentUser?.id ?? '');
      final doctorName = (widget.initial?.doctorName.isNotEmpty == true)
          ? widget.initial!.doctorName
          : (currentUser?.fullName ?? '');
      final doctorSpecialty = (widget.initial?.doctorSpecialty.isNotEmpty == true)
          ? widget.initial!.doctorSpecialty
          : '';

      final p = PrescriptionModel(
        id: id,
        appointmentId: widget.initial?.appointmentId ?? '',
        patientId: _patientId!,
        patientName: _patientName ?? widget.initial?.patientName ?? '',
        doctorId: doctorId,
        doctorName: doctorName,
        doctorSpecialty: doctorSpecialty,
        medicines: [med],
        diagnosis: _diagnosis.text.trim(),
        generalInstructions: _instructions.text.trim(),
        issuedDate: widget.initial?.issuedDate ?? DateTime.now(),
      );

      if (widget.initial == null ||
          (widget.initial?.id.isEmpty == true)) {
        await context.read<PrescriptionProvider>().addPrescription(p);
      } else {
        await context.read<PrescriptionProvider>().updatePrescription(p);
      }

      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Prescription saved successfully');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Failed to save: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = context.watch<PatientProvider>().patients;
    final userRole = context.watch<AuthProvider>().userModel?.role;
    final isAdmin = userRole == UserRole.admin;

    return Scaffold(
      appBar: CustomAppBar(
          title: widget.initial == null || widget.initial?.id.isEmpty == true
              ? 'Create Prescription'
              : 'Edit Prescription'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // If patient is pre-filled from appointment, show read-only info card
              if (_isPreFilled && _patientName != null && _patientName!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingMd),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_rounded, color: AppColors.primary),
                      const SizedBox(width: AppSizes.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Patient',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary)),
                          Text(
                            _patientName!,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              // Otherwise show patient dropdown (for admin or doctor creating new from scratch)
              else if (isAdmin || !_isPreFilled)
                AppDropdownField<String>(
                  label: 'Patient',
                  value: _patientId,
                  items: patients
                      .map((p) =>
                          DropdownMenuItem(value: p.id, child: Text(p.fullName)))
                      .toList(),
                  onChanged: (v) => setState(() {
                    _patientId = v;
                    _patientName =
                        patients.firstWhere((p) => p.id == v).fullName;
                  }),
                  validator: (v) => v == null ? 'Required' : null,
                ),
              const SizedBox(height: AppSizes.md),
              // Medicines section header
              const Text('Medicine',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: AppSizes.sm),
              AppTextField(
                  controller: _medName,
                  label: 'Medicine name',
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
              const SizedBox(height: AppSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                        controller: _medDosage,
                        label: 'Dosage',
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Required' : null),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  Expanded(
                    child: AppTextField(
                        controller: _medFreq,
                        label: 'Frequency',
                        validator: (v) =>
                            v?.isEmpty ?? true ? 'Required' : null),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),
              AppTextField(
                  controller: _medDuration,
                  label: 'Duration (e.g. 7 days)',
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                  controller: _diagnosis,
                  label: 'Diagnosis',
                  validator: (v) => v?.isEmpty ?? true ? 'Required' : null),
              const SizedBox(height: AppSizes.sm),
              AppTextField(
                  controller: _instructions,
                  label: 'Instructions / Notes',
                  maxLines: 3),
              const SizedBox(height: AppSizes.xl),
              PrimaryButton(
                  label: 'Save Prescription',
                  isLoading: _isLoading,
                  onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
