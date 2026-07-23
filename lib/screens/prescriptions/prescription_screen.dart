import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/prescription_model.dart';
import '../../widgets/common_widgets.dart';
import '../../providers/auth_provider.dart';
import '../../providers/prescription_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_textfield.dart';
import 'add_prescription_screen.dart';

class PrescriptionScreen extends StatefulWidget {
  const PrescriptionScreen({super.key});

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final userRole = context.watch<AuthProvider>().userModel?.role;
    final isDoctorOrAdmin = userRole == UserRole.doctor || userRole == UserRole.admin;

    return Consumer<PrescriptionProvider>(
      builder: (context, provider, _) {
        final prescriptions = provider.prescriptions.where((p) {
          final q = _searchQuery.toLowerCase();
          return q.isEmpty ||
              p.doctorName.toLowerCase().contains(q) ||
              p.patientName.toLowerCase().contains(q) ||
              p.diagnosis.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: const CustomAppBar(title: 'Prescriptions'),
          floatingActionButton: isDoctorOrAdmin ? FloatingActionButton.extended(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AddPrescriptionScreen())),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ) : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLg),
                child: SearchTextField(
                  hint: 'Search by doctor, patient, diagnosis...',
                  onChanged: (val) => setState(() => _searchQuery = val),
                  onClear: () => setState(() => _searchQuery = ''),
                ),
              ),
              Expanded(
                child: provider.isLoading && prescriptions.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : prescriptions.isEmpty
                        ? RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: ListView(
                              children: [
                                EmptyStateWidget(
                                  icon: Icons.medication_rounded,
                                  title: 'No Prescriptions',
                                  message: isDoctorOrAdmin
                                      ? 'Add a new prescription using the button below.'
                                      : 'You have no prescriptions yet. Your doctor will add them after your appointment.',
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                  AppSizes.paddingLg, 0, AppSizes.paddingLg, 100),
                              itemCount: prescriptions.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
                              itemBuilder: (context, index) {
                                final p = prescriptions[index];
                                return _PrescriptionCard(prescription: p, showActions: isDoctorOrAdmin);
                              },
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PrescriptionCard extends StatelessWidget {
  final PrescriptionModel prescription;
  final bool showActions;

  const _PrescriptionCard({required this.prescription, this.showActions = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMd),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.radiusCard)),
            ),
            child: Row(
              children: [
                const Icon(Icons.medication_rounded, color: AppColors.primary),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. ${prescription.doctorName}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      Text(
                        prescription.formattedDate,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (showActions)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, color: AppColors.secondary, size: 20),
                        tooltip: 'Edit',
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AddPrescriptionScreen(initial: prescription))),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        tooltip: 'Delete',
                        onPressed: () async {
                          final prov = context.read<PrescriptionProvider>();
                          final ok = await AppDialog.showConfirmation(
                            context: context,
                            title: 'Delete Prescription',
                            message: 'Are you sure you want to delete this prescription?',
                            isDangerous: true,
                          );
                          if (!context.mounted || ok != true) return;
                          await prov.deletePrescription(prescription.id);
                          if (context.mounted) AppSnackbar.showSuccess(context, 'Prescription deleted.');
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (prescription.diagnosis.isNotEmpty) ...[
                  Text('Diagnosis: ${prescription.diagnosis}',
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                  const SizedBox(height: 8),
                ],
                const Text('Medicines:',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                ...prescription.medicines.map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 8, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${m.name} \u2022 ${m.dosage} \u2022 ${m.frequency}',
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                                if (m.instructions != null && m.instructions!.isNotEmpty)
                                  Text(
                                    m.instructions!,
                                    style: const TextStyle(
                                        fontSize: 12, color: AppColors.textSecondary),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                const Divider(),
                const Text('Instructions:',
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(prescription.instructions, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
