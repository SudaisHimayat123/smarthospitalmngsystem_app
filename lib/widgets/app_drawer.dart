import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_sizes.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';

class RoleBasedDrawer extends StatelessWidget {
  const RoleBasedDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userModel;
    if (user == null) return const Drawer();

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white24,
                  backgroundImage: (user.profileImageUrl?.isNotEmpty ?? false)
                      ? NetworkImage(user.profileImageUrl!)
                      : null,
                  onBackgroundImageError: (user.profileImageUrl?.isNotEmpty ?? false)
                      ? (_, __) {}
                      : null,
                  child: (user.profileImageUrl?.isEmpty ?? true)
                      ? const Icon(Icons.person_rounded, size: 40, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  user.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  user.roleDisplayName,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                ),
              ],
            ),
          ),
          
          // --- SHARED: Home ---
          ListTile(
            leading: const Icon(Icons.home_rounded),
            title: Text(user.role == UserRole.admin ? 'Dashboard' : 'Home'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
            },
          ),
          
          // --- PATIENT MENU ---
          if (user.role == UserRole.patient) ...[
            ListTile(
              leading: const Icon(Icons.people_rounded),
              title: const Text('Doctors'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.doctors);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today_rounded),
              title: const Text('Appointments'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.appointmentHistory);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment_rounded),
              title: const Text('Reports'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.reports);
              },
            ),
          ],
          
          // --- DOCTOR MENU ---
          if (user.role == UserRole.doctor) ...[
            ListTile(
              leading: const Icon(Icons.people_rounded),
              title: const Text('Patients'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.patients);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today_rounded),
              title: const Text('Appointments'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.appointmentHistory);
              },
            ),
            ListTile(
              leading: const Icon(Icons.medication_rounded),
              title: const Text('Prescriptions'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.prescriptions);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment_rounded),
              title: const Text('Reports'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.reports);
              },
            ),
          ],
          
          // --- ADMIN MENU ---
          if (user.role == UserRole.admin) ...[
            ListTile(
              leading: const Icon(Icons.medical_services_rounded),
              title: const Text('Doctors'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.doctors);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_rounded),
              title: const Text('Patients'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.patients);
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today_rounded),
              title: const Text('Appointments'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.appointmentHistory);
              },
            ),
            ListTile(
              leading: const Icon(Icons.medication_rounded),
              title: const Text('Prescriptions'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.prescriptions);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assessment_rounded),
              title: const Text('Reports'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.reports);
              },
            ),
          ],

          // --- SHARED ITEMS ---
          ListTile(
            leading: const Icon(Icons.notifications_rounded),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.notifications);
            },
          ),
          
          const Divider(),
          
          if (user.role != UserRole.admin) // Admin might not need profile or might have settings instead
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.profile);
              },
            ),
            
          if (user.role == UserRole.admin) ...[
            ListTile(
              leading: const Icon(Icons.manage_accounts_rounded),
              title: const Text('Users'),
              onTap: () {
                Navigator.pop(context);
                // Assume you might have a users route, or just fallback
                // Navigator.pushNamed(context, AppRoutes.users);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.settings);
              },
            ),
          ],
          
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.logout_rounded),
            title: const Text('Logout'),
            onTap: () {
              Navigator.pop(context);
              final authProv = context.read<AuthProvider>();
              final nav = Navigator.of(context);
              authProv.logout().then((_) {
                nav.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
              });
            },
          ),
        ],
      ),
    );
  }
}
