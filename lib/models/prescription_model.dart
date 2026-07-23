/// Prescription Model
/// Represents a medical prescription issued by a doctor.
library;

class MedicineItem {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? instructions;

  const MedicineItem({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'dosage': dosage,
        'frequency': frequency,
        'duration': duration,
        'instructions': instructions,
      };

  factory MedicineItem.fromMap(Map<String, dynamic> map) => MedicineItem(
        name: map['name'] as String,
        dosage: map['dosage'] as String,
        frequency: map['frequency'] as String,
        duration: map['duration'] as String,
        instructions: map['instructions'] as String?,
      );
}

class PrescriptionModel {
  final String id;
  final String appointmentId;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final List<MedicineItem> medicines;
  final String diagnosis;
  final String generalInstructions;
  final String? followUpDate;
  final DateTime issuedDate;

  const PrescriptionModel({
    required this.id,
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.medicines,
    required this.diagnosis,
    required this.generalInstructions,
    this.followUpDate,
    required this.issuedDate,
  });

  /// Returns formatted issued date
  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${issuedDate.day} ${months[issuedDate.month - 1]} ${issuedDate.year}';
  }

  String get instructions => generalInstructions;

  Map<String, dynamic> toMap() => {
        'id': id,
        'appointmentId': appointmentId,
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctorId,
        'doctorName': doctorName,
        'doctorSpecialty': doctorSpecialty,
        'medicines': medicines.map((m) => m.toMap()).toList(),
        'diagnosis': diagnosis,
        'generalInstructions': generalInstructions,
        'followUpDate': followUpDate,
        'issuedDate': issuedDate.toIso8601String(),
      };

  factory PrescriptionModel.fromMap(Map<String, dynamic> map) =>
      PrescriptionModel(
        id: (map['id'] ?? '') as String,
        appointmentId: (map['appointmentId'] ?? '') as String,
        patientId: (map['patientId'] ?? '') as String,
        patientName: (map['patientName'] ?? '') as String,
        doctorId: (map['doctorId'] ?? '') as String,
        doctorName: (map['doctorName'] ?? '') as String,
        doctorSpecialty: (map['doctorSpecialty'] ?? '') as String,
        medicines: ((map['medicines'] ?? []) as List)
            .map((m) => MedicineItem.fromMap(m as Map<String, dynamic>))
            .toList(),
        diagnosis: (map['diagnosis'] ?? '') as String,
        generalInstructions: (map['generalInstructions'] ?? '') as String,
        followUpDate: map['followUpDate'] as String?,
        issuedDate: map['issuedDate'] != null
            ? DateTime.parse(map['issuedDate'] as String)
            : DateTime.now(),
      );
}
