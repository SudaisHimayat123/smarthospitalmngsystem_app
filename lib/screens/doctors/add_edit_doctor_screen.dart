import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/doctor_model.dart';
import '../../providers/doctor_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class AddEditDoctorScreen extends StatefulWidget {
  final DoctorModel? doctor;
  const AddEditDoctorScreen({super.key, this.doctor});

  @override
  State<AddEditDoctorScreen> createState() => _AddEditDoctorScreenState();
}

class _AddEditDoctorScreenState extends State<AddEditDoctorScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _specCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _qualCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _hospitalCtrl;
  late final TextEditingController _startTimeCtrl;
  late final TextEditingController _endTimeCtrl;

  String? _gender;
  bool _isAvailable = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final d = widget.doctor;
    _nameCtrl = TextEditingController(text: d?.fullName ?? '');
    _emailCtrl = TextEditingController(text: d?.email ?? '');
    _phoneCtrl = TextEditingController(text: d?.phone ?? '');
    _specCtrl = TextEditingController(text: d?.specialty ?? '');
    _deptCtrl = TextEditingController(text: d?.department ?? '');
    _qualCtrl = TextEditingController(text: d?.qualifications.join(', ') ?? '');
    _expCtrl = TextEditingController(text: d?.experienceYears.toString() ?? '');
    _feeCtrl = TextEditingController(text: d?.consultationFee.toStringAsFixed(0) ?? '');
    _hospitalCtrl = TextEditingController(text: d?.hospital ?? '');
    _startTimeCtrl = TextEditingController(text: d?.consultationStartTime.isNotEmpty == true ? d!.consultationStartTime : '09:00 AM');
    _endTimeCtrl = TextEditingController(text: d?.consultationEndTime.isNotEmpty == true ? d!.consultationEndTime : '05:00 PM');
    _gender = d?.gender;
    _isAvailable = d?.isAvailable ?? true;
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _phoneCtrl, _specCtrl, _deptCtrl, _qualCtrl, _expCtrl, _feeCtrl, _hospitalCtrl, _startTimeCtrl, _endTimeCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null && mounted) {
      setState(() => ctrl.text = t.format(context));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      final prov = context.read<DoctorProvider>();
      final id = widget.doctor?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
      final doc = DoctorModel(
        id: id,
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        specialty: _specCtrl.text.trim(),
        department: _deptCtrl.text.trim(),
        qualifications: _qualCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        experienceYears: int.tryParse(_expCtrl.text.trim()) ?? 0,
        consultationFee: double.tryParse(_feeCtrl.text.trim()) ?? 0.0,
        hospital: _hospitalCtrl.text.trim(),
        gender: _gender,
        isAvailable: _isAvailable,
        consultationStartTime: _startTimeCtrl.text,
        consultationEndTime: _endTimeCtrl.text,
        availableDays: widget.doctor?.availableDays ?? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
        biography: widget.doctor?.biography ?? '',
        imageUrl: widget.doctor?.imageUrl ?? '',
        rating: widget.doctor?.rating ?? 0.0,
        totalRatings: widget.doctor?.totalRatings ?? 0,
        totalPatients: widget.doctor?.totalPatients ?? 0,
        reviews: widget.doctor?.reviews ?? [],
        createdAt: widget.doctor?.createdAt ?? DateTime.now(),
      );
      if (widget.doctor == null) {
        await prov.addDoctor(doc);
      } else {
        await prov.updateDoctor(doc);
      }
      if (!mounted) return;
      AppSnackbar.showSuccess(context, widget.doctor == null ? 'Doctor added successfully!' : 'Doctor updated successfully!');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) AppSnackbar.showError(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.doctor == null ? 'Add Doctor' : 'Edit Doctor'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingLg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: 'Personal Information'),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _nameCtrl,
                  label: 'Full Name',
                  prefixIcon: Icons.person_outline,
                  validator: (v) => v == null || v.isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _phoneCtrl,
                  label: 'Phone',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSizes.md),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                    labelText: 'Gender',
                    prefixIcon: Icon(Icons.wc_rounded, color: AppColors.textSecondary),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Male', child: Text('Male')),
                    DropdownMenuItem(value: 'Female', child: Text('Female')),
                    DropdownMenuItem(value: 'Other', child: Text('Other')),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  validator: (v) => v == null ? 'Select gender' : null,
                ),
                const SizedBox(height: AppSizes.xl),
                SectionHeader(title: 'Professional Details'),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _specCtrl,
                  label: 'Specialization',
                  prefixIcon: Icons.medical_services_outlined,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _deptCtrl,
                  label: 'Department',
                  prefixIcon: Icons.local_hospital_outlined,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _qualCtrl,
                  label: 'Qualifications (comma separated)',
                  prefixIcon: Icons.school_outlined,
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _expCtrl,
                        label: 'Experience (Years)',
                        prefixIcon: Icons.work_history_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: AppTextField(
                        controller: _feeCtrl,
                        label: 'Consultation Fee',
                        prefixIcon: Icons.monetization_on_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.md),
                AppTextField(
                  controller: _hospitalCtrl,
                  label: 'Hospital',
                  prefixIcon: Icons.business_outlined,
                ),
                const SizedBox(height: AppSizes.xl),
                SectionHeader(title: 'Availability'),
                const SizedBox(height: AppSizes.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Currently Available'),
                  subtitle: const Text('Toggle doctor availability status'),
                  value: _isAvailable,
                  onChanged: (v) => setState(() => _isAvailable = v),
                  activeThumbColor: AppColors.primary,
                ),
                const SizedBox(height: AppSizes.md),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickTime(_startTimeCtrl),
                        child: AbsorbPointer(
                          child: AppTextField(
                            controller: _startTimeCtrl,
                            label: 'Start Time',
                            prefixIcon: Icons.access_time_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickTime(_endTimeCtrl),
                        child: AbsorbPointer(
                          child: AppTextField(
                            controller: _endTimeCtrl,
                            label: 'End Time',
                            prefixIcon: Icons.access_time_filled,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.xxl),
                PrimaryButton(
                  label: widget.doctor == null ? 'Add Doctor' : 'Update Doctor',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _save,
                ),
                const SizedBox(height: AppSizes.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
