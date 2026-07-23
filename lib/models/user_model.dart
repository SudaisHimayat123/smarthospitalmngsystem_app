/// User Model
/// Represents an authenticated user in the system.
library;

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { patient, doctor, admin }

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String? profileImageUrl;
  final UserRole role;
  final String? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? address;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.profileImageUrl,
    required this.role,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.address,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  /// Returns user's first name for greeting messages
  String get firstName => fullName.split(' ').first;

  /// Returns role as display string
  String get roleDisplayName {
    switch (role) {
      case UserRole.patient:
        return 'Patient';
      case UserRole.doctor:
        return 'Doctor';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  /// Creates a copy with updated fields
  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? profileImageUrl,
    UserRole? role,
    String? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Converts to a Map for Firestore (uses Timestamps for date fields)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'profileImageUrl': profileImageUrl,
      'role': role.name,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'bloodGroup': bloodGroup,
      'address': address,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
      'isActive': isActive,
    };
  }

  /// Constructs from a Firestore document — handles both Timestamp and ISO string
  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return UserModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String? ?? '',
      profileImageUrl: map['profileImageUrl'] as String?,
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.patient,
      ),
      dateOfBirth: map['dateOfBirth'] as String?,
      gender: map['gender'] as String?,
      bloodGroup: map['bloodGroup'] as String?,
      address: map['address'] as String?,
      createdAt: parseDate(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? parseDate(map['updatedAt']) : null,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  /// JSON serialization (for local caching / SharedPreferences)
  String toJson() => jsonEncode({
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'profileImageUrl': profileImageUrl,
        'role': role.name,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'address': address,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'isActive': isActive,
      });

  factory UserModel.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return UserModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String? ?? '',
      profileImageUrl: map['profileImageUrl'] as String?,
      role: UserRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UserRole.patient,
      ),
      dateOfBirth: map['dateOfBirth'] as String?,
      gender: map['gender'] as String?,
      bloodGroup: map['bloodGroup'] as String?,
      address: map['address'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      isActive: map['isActive'] as bool? ?? true,
    );
  }
}
