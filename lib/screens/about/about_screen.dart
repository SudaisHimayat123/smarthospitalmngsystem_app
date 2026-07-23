import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/common_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'About'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo/Header
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.local_hospital_rounded,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    'Smart Hospital',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    'v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.xl),

            // About Section
            _buildSection(
              context,
              'About Us',
              'Smart Hospital is a comprehensive healthcare management system designed to streamline patient care, medical records, and appointments. Our mission is to provide efficient and accessible healthcare services.',
            ),
            const SizedBox(height: AppSizes.lg),

            // Features
            _buildSection(
              context,
              'Features',
              '• Find and book appointments with doctors\n'
              '• Manage medical records and prescriptions\n'
              '• Track medical reports and test results\n'
              '• Real-time notifications\n'
              '• Secure patient data management',
            ),
            const SizedBox(height: AppSizes.lg),

            // Team
            _buildSection(
              context,
              'Our Team',
              'Smart Hospital is developed by a dedicated team of healthcare professionals and software engineers committed to improving healthcare accessibility.',
            ),
            const SizedBox(height: AppSizes.lg),

            // Privacy & Terms
            _buildSection(
              context,
              'Legal',
              'Privacy Policy • Terms of Service • Community Guidelines',
            ),
            const SizedBox(height: AppSizes.xl),

            // Support
            Text(
              'Support',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            ListTile(
              leading: const Icon(Icons.email_rounded),
              title: const Text('Email Support'),
              subtitle: const Text('support@smarthospital.com'),
              onTap: () => AppSnackbar.showInfo(context, 'Coming soon'),
            ),
            ListTile(
              leading: const Icon(Icons.phone_rounded),
              title: const Text('Call Us'),
              subtitle: const Text('+92-300-0000000'),
              onTap: () => AppSnackbar.showInfo(context, 'Coming soon'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSizes.md),
        Text(
          content,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
