import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        children: [
          const SectionHeader(title: 'Preferences'),
          const SizedBox(height: AppSizes.sm),
          _buildCard([
            SwitchListTile(
              title: const Text('Dark Mode'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: _isDarkMode,
              onChanged: (val) {
                setState(() => _isDarkMode = val);
                AppSnackbar.showInfo(context, 'Theme switching requires Provider setup (Phase 2)');
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              title: const Text('Push Notifications'),
              secondary: const Icon(Icons.notifications_outlined),
              value: _notificationsEnabled,
              onChanged: (val) => setState(() => _notificationsEnabled = val),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.language_rounded),
              title: const Text('Language'),
              trailing: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('English', style: TextStyle(color: AppColors.textSecondary)),
                  Icon(Icons.chevron_right_rounded),
                ],
              ),
              onTap: () => AppSnackbar.showInfo(context, 'Language selection'),
            ),
          ]),
          const SizedBox(height: AppSizes.xl),

          const SectionHeader(title: 'Support & Legal'),
          const SizedBox(height: AppSizes.sm),
          _buildCard([
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {},
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Terms & Conditions'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        children: children,
      ),
    );
  }
}
