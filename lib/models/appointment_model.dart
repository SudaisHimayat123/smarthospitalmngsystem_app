/// Appointment Model
/// Represents a hospital appointment between a patient and doctor.
library;

enum AppointmentStatus { upcoming, completed, cancelled, pending }

enum AppointmentPriority { normal, urgent, emergency }

class AppointmentModel {
  final String id;
  final String patientId;
  final String patientName;
  final String patientImageUrl;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorImageUrl;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String reason;
  final AppointmentStatus status;
  final AppointmentPriority priority;
  final bool reminderSet;
  final String? notes;
  final DateTime createdAt;

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientImageUrl,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorImageUrl,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.reason,
    required this.status,
    required this.priority,
    required this.reminderSet,
    this.notes,
    required this.createdAt,
  });

  /// Returns status as display label
  String get statusDisplay {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'Upcoming';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.pending:
        return 'Pending';
    }
  }

  /// Returns priority as display label
  String get priorityDisplay {
    switch (priority) {
      case AppointmentPriority.normal:
        return 'Normal';
      case AppointmentPriority.urgent:
        return 'Urgent';
      case AppointmentPriority.emergency:
        return 'Emergency';
    }
  }

  /// Formats appointment date as readable string
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${appointmentDate.day} ${months[appointmentDate.month - 1]} ${appointmentDate.year}';
  }

  AppointmentModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? patientImageUrl,
    String? doctorId,
    String? doctorName,
    String? doctorSpecialty,
    String? doctorImageUrl,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? reason,
    AppointmentStatus? status,
    AppointmentPriority? priority,
    bool? reminderSet,
    String? notes,
    DateTime? createdAt,
  }) {
    return AppointmentModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      patientImageUrl: patientImageUrl ?? this.patientImageUrl,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialty: doctorSpecialty ?? this.doctorSpecialty,
      doctorImageUrl: doctorImageUrl ?? this.doctorImageUrl,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      reminderSet: reminderSet ?? this.reminderSet,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'patientImageUrl': patientImageUrl,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'doctorImageUrl': doctorImageUrl,
        'appointmentDate': appointmentDate.toIso8601String(),
        'appointmentTime': appointmentTime,
        'reason': reason,
        'status': status.name,
        'priority': priority.name,
        'reminderSet': reminderSet,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppointmentModel.fromMap(Map<String, dynamic> map) =>
      AppointmentModel(
        id: (map['id'] ?? '') as String,
        patientId: (map['patientId'] ?? '') as String,
        patientName: (map['patientName'] ?? '') as String,
        patientImageUrl: (map['patientImageUrl'] ?? '') as String,
        doctorId: (map['doctorId'] ?? '') as String,
        doctorName: (map['doctorName'] ?? '') as String,
        doctorSpecialty: (map['doctorSpecialty'] ?? '') as String,
        doctorImageUrl: (map['doctorImageUrl'] ?? '') as String,
        appointmentDate: map['appointmentDate'] != null
            ? DateTime.parse(map['appointmentDate'] as String)
            : DateTime.now(),
        appointmentTime: (map['appointmentTime'] ?? '') as String,
        reason: (map['reason'] ?? '') as String,
        status: AppointmentStatus.values.firstWhere(
          (s) => s.name == (map['status'] ?? ''),
          orElse: () => AppointmentStatus.pending,
        ),
        priority: AppointmentPriority.values.firstWhere(
          (p) => p.name == (map['priority'] ?? ''),
          orElse: () => AppointmentPriority.normal,
        ),
        reminderSet: map['reminderSet'] as bool? ?? false,
        notes: map['notes'] as String?,
        createdAt: map['createdAt'] != null
            ? DateTime.parse(map['createdAt'] as String)
            : DateTime.now(),
      );
}
