import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';

class RoleProtectedRoute extends StatelessWidget {
  final Widget child;
  final List<UserRole> allowedRoles;

  const RoleProtectedRoute({
    super.key,
    required this.child,
    required this.allowedRoles,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProv, _) {
        final user = authProv.userModel;

        if (user == null) {
          // If not logged in, they shouldn't be here (unless it's auth screens)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, AppRoutes.login);
          });
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (!allowedRoles.contains(user.role)) {
          // Access Denied
          return Scaffold(
            appBar: AppBar(title: const Text('Access Denied')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.security, size: 80, color: Colors.redAccent),
                  const SizedBox(height: 16),
                  const Text(
                    'You do not have permission to access this screen.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
                    },
                    child: const Text('Return to Dashboard'),
                  ),
                ],
              ),
            ),
          );
        }

        return child;
      },
    );
  }
}
