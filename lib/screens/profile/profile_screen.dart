import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.userModel;
    final profileProv = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Profile',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.editProfile),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Column(
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primaryContainer,
                    backgroundImage: (user?.profileImageUrl?.isNotEmpty ?? false)
                        ? NetworkImage(user!.profileImageUrl!)
                        : null,
                    onBackgroundImageError: (user?.profileImageUrl?.isNotEmpty ?? false)
                        ? (_, __) {}
                        : null,
                    child: (user?.profileImageUrl?.isEmpty ?? true)
                          ? const Icon(Icons.person, size: 50, color: AppColors.primary)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  if (!profileProv.isLoading)
                    TextButton.icon(
                      onPressed: () async {
                        final picker = ImagePicker();
                        final profileProvider = context.read<ProfileProvider>();
                        final authProvider = context.read<AuthProvider>();
                        final userId = user?.id ?? '';

                        final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                        if (xfile == null) return;

                        final url = await profileProvider.uploadProfileImage(userId, xfile);
                        if (url != null) {
                          final updated = user?.copyWith(profileImageUrl: url);
                          if (updated != null) {
                            final ok = await profileProvider.updateProfileField(updated);
                            if (ok) {
                              await authProvider.initialize();
                              if (!context.mounted) return;
                              AppSnackbar.showSuccess(context, 'Profile image updated');
                            }
                          }
                        } else {
                          if (!context.mounted) return;
                          AppSnackbar.showError(context, 'Failed to upload image');
                        }
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Change Photo'),
                    )
                  else
                    const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    user?.fullName ?? 'User',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      user?.roleDisplayName ?? '',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xxl),

            // Personal Information Section
            _buildSection(
              context,
              'Personal Information',
              [
                if (user?.dateOfBirth != null)
                  InfoRow(icon: Icons.cake_outlined, label: 'Date of Birth', value: user!.dateOfBirth!),
                if (user?.bloodGroup != null)
                  InfoRow(icon: Icons.bloodtype_outlined, label: 'Blood Group', value: user!.bloodGroup!),
                if (user?.gender != null)
                  InfoRow(icon: Icons.person_outline, label: 'Gender', value: user!.gender!),
              ],
            ),
            const SizedBox(height: AppSizes.xl),

            // Contact Details Section
            _buildSection(
              context,
              'Contact Details',
              [
                if (user?.phone.isNotEmpty ?? false)
                  InfoRow(icon: Icons.phone_outlined, label: 'Phone Number', value: user?.phone ?? ''),
                if (user?.address != null)
                  InfoRow(icon: Icons.location_on_outlined, label: 'Address', value: user!.address!),
              ],
            ),
            const SizedBox(height: AppSizes.xxl),

            // Settings & Logout
            OutlineButton(
              label: 'Settings',
              leadingIcon: Icons.settings_rounded,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            ),
            const SizedBox(height: AppSizes.md),
            PrimaryButton(
              label: 'Logout',
              leadingIcon: Icons.logout_rounded,
              onPressed: () async {
                final confirm = await AppDialog.showConfirmation(
                  context: context,
                  title: 'Logout',
                  message: 'Are you sure you want to log out?',
                  confirmLabel: 'Logout',
                  isDangerous: true,
                );
                if (confirm == true && context.mounted) {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  }
                }
              },
            ),
            const SizedBox(height: AppSizes.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const Divider(),
          const SizedBox(height: AppSizes.sm),
          ...children,
        ],
      ),
    );
  }
}
