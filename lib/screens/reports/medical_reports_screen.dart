import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_textfield.dart';
import 'report_upload_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class MedicalReportsScreen extends StatefulWidget {
  const MedicalReportsScreen({super.key});

  @override
  State<MedicalReportsScreen> createState() => _MedicalReportsScreenState();
}

class _MedicalReportsScreenState extends State<MedicalReportsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final userRole = context.watch<AuthProvider>().userModel?.role;
    final isDoctorOrAdmin = userRole == UserRole.doctor || userRole == UserRole.admin;

    return Consumer<ReportProvider>(
      builder: (context, provider, _) {
        final reports = provider.reports.where((r) {
          final q = _searchQuery.toLowerCase();
          return q.isEmpty ||
              r.reportName.toLowerCase().contains(q) ||
              r.type.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Medical Reports',
            actions: [
              if (isDoctorOrAdmin)
                IconButton(
                  icon: const Icon(Icons.file_upload_outlined),
                  tooltip: 'Upload Report',
                  onPressed: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const ReportUploadScreen())),
                ),
            ],
          ),
          floatingActionButton: isDoctorOrAdmin ? FloatingActionButton.extended(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ReportUploadScreen())),
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Upload'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ) : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLg),
                child: SearchTextField(
                  hint: 'Search by report name or type...',
                  onChanged: (val) => setState(() => _searchQuery = val),
                  onClear: () => setState(() => _searchQuery = ''),
                ),
              ),
              Expanded(
                child: provider.isLoading && reports.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : reports.isEmpty
                        ? RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: ListView(
                              children: const [
                                EmptyStateWidget(
                                  icon: Icons.folder_off_outlined,
                                  title: 'No Reports',
                                  message: 'Upload a medical report using the button below.',
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                  AppSizes.paddingLg, 0, AppSizes.paddingLg, 100),
                              itemCount: reports.length,
                              separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
                              itemBuilder: (context, index) {
                                final report = reports[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                                    boxShadow: AppColors.cardShadow,
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(AppSizes.paddingMd),
                                    leading: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryContainer.withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                                      ),
                                      child: const Icon(Icons.description_outlined,
                                          color: AppColors.primary),
                                    ),
                                    title: Text(report.reportName,
                                        style: const TextStyle(fontWeight: FontWeight.w600)),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(report.type),
                                          const SizedBox(height: 2),
                                          Text(report.formattedDate,
                                              style: const TextStyle(fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    isThreeLine: true,
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if ((report.fileUrl ?? '').isNotEmpty)
                                          IconButton(
                                            icon: const Icon(Icons.download_rounded,
                                                color: AppColors.primary),
                                            tooltip: 'Download',
                                            onPressed: () async {
                                              if (report.fileUrl != null && report.fileUrl!.isNotEmpty) {
                                                final url = Uri.parse(report.fileUrl!);
                                                if (await canLaunchUrl(url)) {
                                                  await launchUrl(url);
                                                } else {
                                                  if (context.mounted) {
                                                    AppSnackbar.showError(context, 'Could not open file.');
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                        if (isDoctorOrAdmin)
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline,
                                                color: AppColors.error),
                                            tooltip: 'Delete',
                                            onPressed: () async {
                                              final prov = context.read<ReportProvider>();
                                              final ok = await AppDialog.showConfirmation(
                                                context: context,
                                                title: 'Delete Report',
                                                message:
                                                    'Are you sure you want to delete "${report.reportName}"? This will also delete the associated file.',
                                                isDangerous: true,
                                              );
                                              if (!context.mounted || ok != true) return;
                                              await prov.deleteReport(report.id);
                                              if (context.mounted) {
                                                AppSnackbar.showSuccess(
                                                    context, 'Report deleted successfully.');
                                              }
                                            },
                                          ),
                                      ],
                                    ),
                                  ),
                                );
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
