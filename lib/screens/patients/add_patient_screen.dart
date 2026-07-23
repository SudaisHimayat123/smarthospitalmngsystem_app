import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/patient_model.dart';
import '../../providers/patient_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class AddPatientScreen extends StatefulWidget {
  /// If provided, the screen enters Edit mode for this patient.
  final PatientModel? initial;
  const AddPatientScreen({super.key, this.initial});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();

  // Personal info controllers
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _address = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final p = widget.initial!;
      _fullName.text = p.fullName;
      _email.text = p.email;
      _phone.text = p.phone;
      _dob.text = p.dateOfBirth;
      _address.text = p.address;
      _emergencyName.text = p.emergencyContactName;
      _emergencyPhone.text = p.emergencyContactPhone;
      _gender = p.gender.isNotEmpty ? p.gender : null;
      _bloodGroup = p.bloodGroup.isNotEmpty ? p.bloodGroup : null;
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _dob.dispose();
    _address.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final provider = context.read<PatientProvider>();
      final now = DateTime.now();

      final patient = PatientModel(
        id: widget.initial?.id ?? 'pat_${now.millisecondsSinceEpoch}',
        fullName: _fullName.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        imageUrl: widget.initial?.imageUrl ?? '',
        dateOfBirth: _dob.text.trim(),
        gender: _gender ?? '',
        bloodGroup: _bloodGroup ?? '',
        address: _address.text.trim(),
        allergies: widget.initial?.allergies ?? [],
        currentMedications: widget.initial?.currentMedications ?? [],
        medicalHistory: widget.initial?.medicalHistory ?? [],
        emergencyContactName: _emergencyName.text.trim(),
        emergencyContactPhone: _emergencyPhone.text.trim(),
        registeredAt: widget.initial?.registeredAt ?? now,
        updatedAt: now,
        isActive: true,
      );

      if (_isEdit) {
        await provider.updatePatient(patient);
      } else {
        await provider.addPatient(patient);
      }

      if (!mounted) return;
      AppSnackbar.showSuccess(context, _isEdit ? 'Patient updated' : 'Patient registered');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Failed to save patient. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: _isEdit ? 'Edit Patient' : 'Register Patient'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Personal Information ──────────────────────────────────────
              _sectionTitle(context, 'Personal Information'),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _fullName,
                label: 'Full Name',
                prefixIcon: Icons.person_outline,
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Full name is required' : null,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _email,
                label: 'Email Address',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                validator: (v) {
                  if (v?.trim().isEmpty ?? true) return 'Email is required';
                  if (!v!.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _phone,
                label: 'Phone Number',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_outlined,
                validator: (v) => (v?.trim().isEmpty ?? true) ? 'Phone number is required' : null,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _dob,
                label: 'Date of Birth (YYYY-MM-DD)',
                keyboardType: TextInputType.datetime,
                prefixIcon: Icons.cake_outlined,
              ),
              const SizedBox(height: AppSizes.md),
              AppDropdownField<String>(
                label: 'Gender',
                value: _gender,
                items: _genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v),
              ),
              const SizedBox(height: AppSizes.md),
              AppDropdownField<String>(
                label: 'Blood Group',
                value: _bloodGroup,
                items: _bloodGroups
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) => setState(() => _bloodGroup = v),
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _address,
                label: 'Address',
                prefixIcon: Icons.location_on_outlined,
                maxLines: 2,
              ),
              const SizedBox(height: AppSizes.xl),

              // ─── Emergency Contact ─────────────────────────────────────────
              _sectionTitle(context, 'Emergency Contact'),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _emergencyName,
                label: 'Emergency Contact Name',
                prefixIcon: Icons.contact_emergency_outlined,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(
                controller: _emergencyPhone,
                label: 'Emergency Contact Phone',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_callback_outlined,
              ),
              const SizedBox(height: AppSizes.xxl),

              // ─── Submit ────────────────────────────────────────────────────
              PrimaryButton(
                label: _isEdit ? 'Update Patient' : 'Register Patient',
                isLoading: _isLoading,
                leadingIcon: _isEdit ? Icons.save_rounded : Icons.person_add_rounded,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSizes.xl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
    );
  }
}
