import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/patient_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/common_widgets.dart';

class PatientManagementScreen extends StatefulWidget {
  const PatientManagementScreen({super.key});

  @override
  State<PatientManagementScreen> createState() => _PatientManagementScreenState();
}

class _PatientManagementScreenState extends State<PatientManagementScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientProvider>();
    final patients = provider.patients;
    final filteredPatients = patients.where((p) {
      final query = _searchQuery.toLowerCase();
      return p.fullName.toLowerCase().contains(query) ||
             p.id.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Patients List'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingLg),
            child: SearchTextField(
              hint: 'Search by name or ID...',
              onChanged: (val) {
                setState(() => _searchQuery = val);
              },
              onClear: () {
                setState(() => _searchQuery = '');
              },
            ),
          ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredPatients.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.person_off_rounded,
                        title: 'No Patients Found',
                        message: 'Try a different search term.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSizes.paddingLg),
                        itemCount: filteredPatients.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
                        itemBuilder: (context, index) {
                          return PatientCard(
                            patient: filteredPatients[index],
                            onTap: () {
                              AppSnackbar.showInfo(context, 'Viewing medical history for ${filteredPatients[index].firstName}');
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addPatient),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
    );
  }
}
