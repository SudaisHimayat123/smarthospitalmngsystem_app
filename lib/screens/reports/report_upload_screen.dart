import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_sizes.dart';
import 'package:flutter/foundation.dart';
import '../../models/report_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../../models/user_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';

class ReportUploadScreen extends StatefulWidget {
  const ReportUploadScreen({super.key});

  @override
  State<ReportUploadScreen> createState() => _ReportUploadScreenState();
}

class _ReportUploadScreenState extends State<ReportUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  ReportType _type = ReportType.other;
  String? _selectedPatientId;
  PlatformFile? _pickedFile;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true,
    );

    if (result != null) {
      setState(() => _pickedFile = result.files.first);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_pickedFile == null) {
      AppSnackbar.showError(context, 'Please select a file');
      return;
    }
    if (_selectedPatientId == null) {
      AppSnackbar.showError(context, 'Please select a patient');
      return;
    }

    setState(() => _isLoading = true);
    final reportProvider = context.read<ReportProvider>();
    final authProvider = context.read<AuthProvider>();
    final currentUser = authProvider.userModel;
    
    try {
      final id = 'rpt_${DateTime.now().millisecondsSinceEpoch}';
      final ext = _pickedFile!.name.split('.').last;
      final path = 'reports/${_selectedPatientId!}/$id.$ext';
      
      String contentType = 'application/octet-stream';
      if (ext == 'pdf') { contentType = 'application/pdf'; }
      else if (ext == 'doc' || ext == 'docx') { contentType = 'application/msword'; }
      
      String? url;
      if (kIsWeb) {
        if (_pickedFile!.bytes == null) {
          throw Exception("File bytes are null on web");
        }
        url = await StorageService().uploadBytes(
          path: path,
          bytes: _pickedFile!.bytes!,
          contentType: contentType,
        );
      } else {
        // On mobile/desktop, use path if bytes are null
        if (_pickedFile!.bytes != null) {
          url = await StorageService().uploadBytes(
            path: path,
            bytes: _pickedFile!.bytes!,
            contentType: contentType,
          );
        } else if (_pickedFile!.path != null) {
          final xFile = XFile(_pickedFile!.path!);
          url = await StorageService().uploadFile(
            path: path,
            imageFile: xFile,
          );
        } else {
          throw Exception("Could not read file");
        }
      }
      
      final report = ReportModel(
        id: id,
        patientId: _selectedPatientId!,
        patientName: '',
        doctorId: currentUser?.role == UserRole.doctor ? (currentUser?.id ?? '') : '',
        doctorName: currentUser?.role == UserRole.doctor ? (currentUser?.fullName ?? '') : '',
        title: _titleCtrl.text.trim(),
        reportType: _type,
        description: '',
        status: ReportStatus.ready,
        uploadDate: DateTime.now(),
        fileUrl: url,
        fileName: _pickedFile!.name,
        fileType: ext,
        uploadedBy: currentUser?.id,
      );

      await reportProvider.addReport(report);
      if (!mounted) return;
      AppSnackbar.showSuccess(context, 'Report uploaded successfully.');
      Navigator.pop(context, true);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Firebase Error: ${e.message}');
    } catch (e) {
      if (!mounted) return;
      AppSnackbar.showError(context, 'Failed to upload report: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = context.watch<PatientProvider>().patients;
    return Scaffold(
      appBar: const CustomAppBar(title: 'Upload Report'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppDropdownField<String>(
                label: 'Patient',
                value: _selectedPatientId,
                items: patients.map((p) => DropdownMenuItem(value: p.id, child: Text(p.fullName))).toList(),
                onChanged: (v) => setState(() => _selectedPatientId = v),
                validator: (v) => v == null ? 'Required' : null,
              ),
              const SizedBox(height: AppSizes.md),
              AppTextField(controller: _titleCtrl, label: 'Report Title', validator: (v) => (v?.isEmpty ?? true) ? 'Required' : null),
              const SizedBox(height: AppSizes.md),
              DropdownButtonFormField<ReportType>(
                initialValue: _type,
                items: ReportType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                onChanged: (v) => setState(() => _type = v ?? ReportType.other),
                decoration: const InputDecoration(labelText: 'Report Type'),
              ),
              const SizedBox(height: AppSizes.md),
              ElevatedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Select Document (PDF/Word)'),
              ),
              if (_pickedFile != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Selected: ${_pickedFile!.name} (${(_pickedFile!.size / 1024).toStringAsFixed(1)} KB)'),
                ),
              const SizedBox(height: AppSizes.xl),
              PrimaryButton(
                label: 'Upload',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

