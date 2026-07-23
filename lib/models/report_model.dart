/// Medical Report Model
/// Represents a medical report (lab test, imaging, etc.) for a patient.
library;

enum ReportType {
  bloodTest,
  xRay,
  mri,
  ultrasound,
  ctScan,
  ecg,
  urine,
  pathology,
  other,
}

enum ReportStatus { pending, ready, reviewed }

class ReportModel {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String title;
  final ReportType reportType;
  final String description;
  final ReportStatus status;
  final DateTime uploadDate;
  final String? fileUrl;
  final String? fileName;
  final String? fileType;
  final String? uploadedBy;
  final String? labName;
  final String? findings;

  const ReportModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.title,
    required this.reportType,
    required this.description,
    required this.status,
    required this.uploadDate,
    this.fileUrl,
    this.fileName,
    this.fileType,
    this.uploadedBy,
    this.labName,
    this.findings,
  });

  /// Returns type as display string
  String get reportTypeDisplay {
    switch (reportType) {
      case ReportType.bloodTest:
        return 'Blood Test';
      case ReportType.xRay:
        return 'X-Ray';
      case ReportType.mri:
        return 'MRI Scan';
      case ReportType.ultrasound:
        return 'Ultrasound';
      case ReportType.ctScan:
        return 'CT Scan';
      case ReportType.ecg:
        return 'ECG';
      case ReportType.urine:
        return 'Urine Test';
      case ReportType.pathology:
        return 'Pathology';
      case ReportType.other:
        return 'Other';
    }
  }

  /// Returns status as display string
  String get statusDisplay {
    switch (status) {
      case ReportStatus.pending:
        return 'Pending';
      case ReportStatus.ready:
        return 'Ready';
      case ReportStatus.reviewed:
        return 'Reviewed';
    }
  }

  /// Returns formatted upload date
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${uploadDate.day} ${months[uploadDate.month - 1]} ${uploadDate.year}';
  }

  String get reportName => title;
  String get type => reportTypeDisplay;

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'title': title,
        'reportType': reportType.name,
        'description': description,
        'status': status.name,
        'uploadDate': uploadDate.toIso8601String(),
        'fileUrl': fileUrl,
        'fileName': fileName,
        'fileType': fileType,
        'uploadedBy': uploadedBy,
        'labName': labName,
        'findings': findings,
      };

  factory ReportModel.fromMap(Map<String, dynamic> map) => ReportModel(
        id: (map['id'] ?? '') as String,
        patientId: (map['patientId'] ?? '') as String,
        patientName: (map['patientName'] ?? '') as String,
        doctorId: (map['doctorId'] ?? '') as String,
        doctorName: (map['doctorName'] ?? '') as String,
        title: (map['title'] ?? '') as String,
        reportType: ReportType.values.firstWhere(
          (t) => t.name == (map['reportType'] ?? ''),
          orElse: () => ReportType.other,
        ),
        description: (map['description'] ?? '') as String,
        status: ReportStatus.values.firstWhere(
          (s) => s.name == (map['status'] ?? ''),
          orElse: () => ReportStatus.pending,
        ),
        uploadDate: map['uploadDate'] != null
            ? DateTime.parse(map['uploadDate'] as String)
            : DateTime.now(),
        fileUrl: map['fileUrl'] as String?,
        fileName: map['fileName'] as String?,
        fileType: map['fileType'] as String?,
        uploadedBy: map['uploadedBy'] as String?,
        labName: map['labName'] as String?,
        findings: map['findings'] as String?,
      );
}
