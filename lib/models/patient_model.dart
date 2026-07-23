/// Patient Model
/// Represents a patient registered in the hospital system.
library;

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalHistoryEntry {
  final String condition;
  final String diagnosis;
  final String treatment;
  final DateTime date;
  final String doctorName;

  const MedicalHistoryEntry({
    required this.condition,
    required this.diagnosis,
    required this.treatment,
    required this.date,
    required this.doctorName,
  });

  Map<String, dynamic> toMap() => {
        'condition': condition,
        'diagnosis': diagnosis,
        'treatment': treatment,
        'date': date.toIso8601String(),
        'doctorName': doctorName,
      };

  factory MedicalHistoryEntry.fromMap(Map<String, dynamic> map) =>
      MedicalHistoryEntry(
        condition: map['condition'] as String,
        diagnosis: map['diagnosis'] as String,
        treatment: map['treatment'] as String,
        date: DateTime.parse(map['date'] as String),
        doctorName: map['doctorName'] as String,
      );
}

class PatientModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String imageUrl;
  final String dateOfBirth;
  final String gender;
  final String bloodGroup;
  final String address;
  final List<String> allergies;
  final List<String> currentMedications;
  final List<MedicalHistoryEntry> medicalHistory;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final DateTime registeredAt;
  final DateTime? updatedAt;
  final bool isActive;

  const PatientModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.imageUrl,
    required this.dateOfBirth,
    required this.gender,
    required this.bloodGroup,
    required this.address,
    required this.allergies,
    required this.currentMedications,
    required this.medicalHistory,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.registeredAt,
    this.updatedAt,
    this.isActive = true,
  });

  /// Calculates patient age from date of birth
  int get age {
    final dob = DateTime.tryParse(dateOfBirth);
    if (dob == null) return 0;
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  /// Returns first name for display
  String get firstName => fullName.split(' ').first;

  /// Returns allergies as comma-separated string
  String get allergiesDisplay =>
      allergies.isEmpty ? 'None' : allergies.join(', ');

  PatientModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? imageUrl,
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? address,
    List<String>? allergies,
    List<String>? currentMedications,
    List<MedicalHistoryEntry>? medicalHistory,
    String? emergencyContactName,
    String? emergencyContactPhone,
    DateTime? registeredAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return PatientModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      allergies: allergies ?? this.allergies,
      currentMedications: currentMedications ?? this.currentMedications,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      emergencyContactName:
          emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      registeredAt: registeredAt ?? this.registeredAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'imageUrl': imageUrl,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'address': address,
        'allergies': allergies,
        'currentMedications': currentMedications,
        'medicalHistory': medicalHistory.map((e) => e.toMap()).toList(),
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'registeredAt': Timestamp.fromDate(registeredAt),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': isActive,
      };

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    DateTime? parseDateNullable(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return PatientModel(
      id: (map['id'] ?? '') as String,
      fullName: (map['fullName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: map['phone'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      dateOfBirth: map['dateOfBirth'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      bloodGroup: map['bloodGroup'] as String? ?? '',
      address: map['address'] as String? ?? '',
      allergies: List<String>.from(map['allergies'] as List? ?? []),
      currentMedications:
          List<String>.from(map['currentMedications'] as List? ?? []),
      medicalHistory: ((map['medicalHistory'] as List?) ?? [])
          .map((e) =>
              MedicalHistoryEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      emergencyContactName: map['emergencyContactName'] as String? ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] as String? ?? '',
      registeredAt: parseDate(map['registeredAt']),
      updatedAt: parseDateNullable(map['updatedAt']),
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  String toJson() => jsonEncode({
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'imageUrl': imageUrl,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'address': address,
        'allergies': allergies,
        'currentMedications': currentMedications,
        'medicalHistory': medicalHistory.map((e) => e.toMap()).toList(),
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'registeredAt': registeredAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'isActive': isActive,
      });

  factory PatientModel.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return PatientModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      dateOfBirth: map['dateOfBirth'] as String? ?? '',
      gender: map['gender'] as String? ?? '',
      bloodGroup: map['bloodGroup'] as String? ?? '',
      address: map['address'] as String? ?? '',
      allergies: List<String>.from(map['allergies'] as List? ?? []),
      currentMedications:
          List<String>.from(map['currentMedications'] as List? ?? []),
      medicalHistory: ((map['medicalHistory'] as List?) ?? [])
          .map((e) =>
              MedicalHistoryEntry.fromMap(e as Map<String, dynamic>))
          .toList(),
      emergencyContactName: map['emergencyContactName'] as String? ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] as String? ?? '',
      registeredAt: DateTime.parse(map['registeredAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      isActive: map['isActive'] as bool? ?? true,
    );
  }
}
