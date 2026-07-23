import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/doctor_model.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/common_widgets.dart';

class DoctorDetailScreen extends StatelessWidget {
  final DoctorModel doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Doctor Details',
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => AppSnackbar.showSuccess(context, 'Added to favorites'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Profile
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingLg),
              color: isDark ? AppColors.darkCard : AppColors.primaryContainer.withValues(alpha: 0.3),
              child: Row(
                children: [
                  Hero(
                    tag: 'doctor_avatar_${doctor.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      child: CachedNetworkImage(
                        imageUrl: doctor.imageUrl,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorWidget: (context, error, stackTrace) => Container(
                          width: 100,
                          height: 100,
                          color: AppColors.primaryContainer,
                          child: const Icon(Icons.person, color: AppColors.primary, size: 50),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.fullName,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialty,
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Colors.orange, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${doctor.rating} (${doctor.totalRatings} reviews)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Stats Row
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingLg),
              child: Row(
                children: [
                  Expanded(child: _StatBox(label: 'Experience', value: doctor.experienceDisplay, icon: Icons.work_outline_rounded)),
                  const SizedBox(width: AppSizes.md),
                  Expanded(child: _StatBox(label: 'Patients', value: '1K+', icon: Icons.people_outline_rounded)),
                  const SizedBox(width: AppSizes.md),
                  Expanded(child: _StatBox(label: 'Rating', value: doctor.rating.toString(), icon: Icons.star_outline_rounded)),
                ],
              ),
            ),

            // About Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(title: 'About Doctor'),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    doctor.about,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: AppSizes.xl),

                  // Info
                  const SectionHeader(title: 'Information'),
                  const SizedBox(height: AppSizes.sm),
                  InfoRow(icon: Icons.local_hospital_outlined, label: 'Hospital', value: doctor.hospitalName),
                  InfoRow(icon: Icons.school_outlined, label: 'Qualification', value: doctor.qualification),
                  InfoRow(icon: Icons.payments_outlined, label: 'Consultation Fee', value: doctor.feeDisplay),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: PrimaryButton(
          label: 'Book Appointment',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.appointmentBooking, arguments: doctor),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatBox({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMd),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

