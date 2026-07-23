import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullName = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  final _address = TextEditingController();

  String? _gender;
  String? _bloodGroup;
  bool _isLoading = false;
  bool _initialized = false;

  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final user = context.read<AuthProvider>().userModel;
      if (user != null) {
        _fullName.text = user.fullName;
        _phone.text = user.phone;
        _dob.text = user.dateOfBirth ?? '';
        _address.text = user.address ?? '';
        _gender = user.gender;
        _bloodGroup = user.bloodGroup;
      }
    }
  }

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _dob.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final profileProvider = context.read<ProfileProvider>();
      final currentUser = authProvider.userModel;
      if (currentUser == null) return;

      final updated = currentUser.copyWith(
        fullName: _fullName.text.trim(),
        phone: _phone.text.trim(),
        dateOfBirth: _dob.text.trim().isEmpty ? null : _dob.text.trim(),
        address: _address.text.trim().isEmpty ? null : _address.text.trim(),
        gender: _gender,
        bloodGroup: _bloodGroup,
        updatedAt: DateTime.now(),
      );

      final ok = await profileProvider.updateProfileField(updated);
      if (!mounted) return;
      if (ok) {
        // Refresh auth state so dashboard/profile reflects changes immediately
        await authProvider.initialize();
        if (!mounted) return;
        AppSnackbar.showSuccess(context, 'Profile updated successfully');
        Navigator.pop(context, true);
      } else {
        AppSnackbar.showError(context, profileProvider.error ?? 'Failed to update profile');
      }
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userModel;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Edit Profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Read-only info ────────────────────────────────────────────
              if (user != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSizes.paddingMd),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Email (${user.email}) and role cannot be changed here.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.xl),
              ],

              // ─── Editable fields ───────────────────────────────────────────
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
              const SizedBox(height: AppSizes.xxl),

              // ─── Save ──────────────────────────────────────────────────────
              PrimaryButton(
                label: 'Save Changes',
                isLoading: _isLoading,
                leadingIcon: Icons.save_rounded,
                onPressed: _save,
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
