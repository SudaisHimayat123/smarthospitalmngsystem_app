import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/doctor_model.dart';
import '../../providers/doctor_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/common_widgets.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  List<DoctorModel> _allDoctors = [];
  List<DoctorModel> _filteredDoctors = [];
  String _searchQuery = '';
  bool _isGridView = false;

  final List<String> _departments = ['All', 'Cardiology', 'Neurology', 'Orthopedics', 'Pediatrics', 'Dentistry', 'Gynecology', 'Dermatology', 'Psychiatry'];
  String _selectedDept = 'All';

  void _filterDoctors(List<DoctorModel> doctors) {
    setState(() {
      _allDoctors = doctors;
      _filteredDoctors = _allDoctors.where((doc) {
        final matchesSearch = doc.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            doc.specialty.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesDept = _selectedDept == 'All' || doc.specialty == _selectedDept;
        return matchesSearch && matchesDept;
      }).toList();
    });
  }

  Future<void> _confirmDelete(BuildContext context, DoctorModel doctor) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Doctor'),
        content: Text('Are you sure you want to delete Dr. ${doctor.fullName}? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    try {
      await context.read<DoctorProvider>().deleteDoctor(doctor.id);
      if (context.mounted) AppSnackbar.showSuccess(context, 'Doctor deleted successfully.');
    } catch (e) {
      if (context.mounted) AppSnackbar.showError(context, 'Failed to delete doctor.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DoctorProvider>(
      builder: (context, provider, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_allDoctors != provider.doctors) {
            _filterDoctors(provider.doctors);
          }
        });

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Find Doctors',
            actions: [
              IconButton(
                icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
                onPressed: () => setState(() => _isGridView = !_isGridView),
                tooltip: _isGridView ? 'List View' : 'Grid View',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.addEditDoctor),
            icon: const Icon(Icons.person_add_rounded),
            label: const Text('Add Doctor'),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSizes.paddingLg),
                child: SearchTextField(
                  hint: 'Search doctor or specialty...',
                  onChanged: (val) {
                    _searchQuery = val;
                    _filterDoctors(provider.doctors);
                  },
                  onClear: () {
                    _searchQuery = '';
                    _filterDoctors(provider.doctors);
                  },
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLg),
                  scrollDirection: Axis.horizontal,
                  itemCount: _departments.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                  itemBuilder: (context, index) {
                    final dept = _departments[index];
                    final isSelected = dept == _selectedDept;
                    return ChoiceChip(
                      label: Text(dept),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          _selectedDept = dept;
                          _filterDoctors(provider.doctors);
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Expanded(
                child: provider.isLoading && _filteredDoctors.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredDoctors.isEmpty
                        ? RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: ListView(
                              children: const [
                                EmptyStateWidget(
                                  icon: Icons.person_off_rounded,
                                  title: 'No Doctors Found',
                                  message: 'Add a new doctor or adjust your search filters.',
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async => provider.init(),
                            child: _isGridView
                                ? GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(AppSizes.paddingLg, 0, AppSizes.paddingLg, 100),
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      childAspectRatio: 0.75,
                                      crossAxisSpacing: AppSizes.md,
                                      mainAxisSpacing: AppSizes.md,
                                    ),
                                    itemCount: _filteredDoctors.length,
                                    itemBuilder: (context, index) {
                                      final doc = _filteredDoctors[index];
                                      return Stack(
                                        children: [
                                          DoctorGridCard(
                                            doctor: doc,
                                            onTap: () => Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: doc),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: _ActionMenu(doctor: doc, onDelete: () => _confirmDelete(context, doc)),
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(AppSizes.paddingLg, 0, AppSizes.paddingLg, 100),
                                    itemCount: _filteredDoctors.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
                                    itemBuilder: (context, index) {
                                      final doc = _filteredDoctors[index];
                                      return DoctorCard(
                                        doctor: doc,
                                        onTap: () => Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: doc),
                                        trailing: _ActionMenu(doctor: doc, onDelete: () => _confirmDelete(context, doc)),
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

class _ActionMenu extends StatelessWidget {
  final DoctorModel doctor;
  final VoidCallback onDelete;

  const _ActionMenu({required this.doctor, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, size: 20),
      onSelected: (value) {
        if (value == 'edit') {
          Navigator.pushNamed(context, AppRoutes.addEditDoctor, arguments: doctor);
        } else if (value == 'delete') {
          onDelete();
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Edit')])),
        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, size: 18, color: AppColors.error), SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppColors.error))])),
      ],
    );
  }
}
