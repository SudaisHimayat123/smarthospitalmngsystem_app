/// Doctor Model
/// Represents a doctor in the hospital system.
library;

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorReview {
  final String reviewerName;
  final String reviewerImageUrl;
  final double rating;
  final String comment;
  final DateTime date;

  const DoctorReview({
    required this.reviewerName,
    required this.reviewerImageUrl,
    required this.rating,
    required this.comment,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'reviewerName': reviewerName,
        'reviewerImageUrl': reviewerImageUrl,
        'rating': rating,
        'comment': comment,
        'date': date.toIso8601String(),
      };

  factory DoctorReview.fromMap(Map<String, dynamic> map) => DoctorReview(
        reviewerName: map['reviewerName'] as String,
        reviewerImageUrl: map['reviewerImageUrl'] as String,
        rating: (map['rating'] as num).toDouble(),
        comment: map['comment'] as String,
        date: DateTime.parse(map['date'] as String),
      );
}

class DoctorModel {
  final String id;
  final String fullName;
  final String specialty;
  final String department;
  final String imageUrl;
  final String biography;
  final List<String> qualifications;
  final int experienceYears;
  final double rating;
  final int totalRatings;
  final int totalPatients;
  final String hospital;
  final List<String> availableDays;
  final String consultationStartTime;
  final String consultationEndTime;
  final double consultationFee;
  final bool isAvailable;
  final String email;
  final String phone;
  final String? gender;
  final List<DoctorReview> reviews;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const DoctorModel({
    required this.id,
    required this.fullName,
    required this.specialty,
    required this.department,
    required this.imageUrl,
    required this.biography,
    required this.qualifications,
    required this.experienceYears,
    required this.rating,
    required this.totalRatings,
    required this.totalPatients,
    required this.hospital,
    required this.availableDays,
    required this.consultationStartTime,
    required this.consultationEndTime,
    required this.consultationFee,
    required this.isAvailable,
    required this.email,
    required this.phone,
    this.gender,
    required this.reviews,
    this.createdAt,
    this.updatedAt,
  });

  /// Returns formatted availability time range
  String get timingDisplay => '$consultationStartTime - $consultationEndTime';

  /// Returns shortened name: "Dr. Smith"
  String get shortName => 'Dr. ${fullName.split(' ').last}';

  /// Returns experience display string
  String get experienceDisplay => '$experienceYears yrs exp.';

  /// Returns available days as comma-separated string
  String get availableDaysDisplay => availableDays.join(', ');

  /// Returns formatted consultation fee
  String get feeDisplay => 'PKR ${consultationFee.toStringAsFixed(0)}';

  // Compatibility getters
  String get about => biography;
  String get hospitalName => hospital;
  String get qualification => qualifications.join(', ');
  String get specializationsDisplay => specialty;
  String get firstName => fullName.split(' ').first;
  String get lastName => fullName.split(' ').last;

  DoctorModel copyWith({
    String? id,
    String? fullName,
    String? specialty,
    String? department,
    String? imageUrl,
    String? biography,
    List<String>? qualifications,
    int? experienceYears,
    double? rating,
    int? totalRatings,
    int? totalPatients,
    String? hospital,
    List<String>? availableDays,
    String? consultationStartTime,
    String? consultationEndTime,
    double? consultationFee,
    bool? isAvailable,
    String? email,
    String? phone,
    String? gender,
    List<DoctorReview>? reviews,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DoctorModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      specialty: specialty ?? this.specialty,
      department: department ?? this.department,
      imageUrl: imageUrl ?? this.imageUrl,
      biography: biography ?? this.biography,
      qualifications: qualifications ?? this.qualifications,
      experienceYears: experienceYears ?? this.experienceYears,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      totalPatients: totalPatients ?? this.totalPatients,
      hospital: hospital ?? this.hospital,
      availableDays: availableDays ?? this.availableDays,
      consultationStartTime: consultationStartTime ?? this.consultationStartTime,
      consultationEndTime: consultationEndTime ?? this.consultationEndTime,
      consultationFee: consultationFee ?? this.consultationFee,
      isAvailable: isAvailable ?? this.isAvailable,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      reviews: reviews ?? this.reviews,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'specialty': specialty,
        'department': department,
        'imageUrl': imageUrl,
        'biography': biography,
        'qualifications': qualifications,
        'experienceYears': experienceYears,
        'rating': rating,
        'totalRatings': totalRatings,
        'totalPatients': totalPatients,
        'hospital': hospital,
        'availableDays': availableDays,
        'consultationStartTime': consultationStartTime,
        'consultationEndTime': consultationEndTime,
        'consultationFee': consultationFee,
        'isAvailable': isAvailable,
        'email': email,
        'phone': phone,
        'gender': gender,
        'reviews': reviews.map((r) => r.toMap()).toList(),
        'createdAt': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    return DoctorModel(
      id: (map['id'] ?? '') as String,
      fullName: (map['fullName'] ?? '') as String,
      specialty: (map['specialty'] ?? '') as String,
      department: (map['department'] ?? '') as String,
      imageUrl: map['imageUrl'] as String? ?? '',
      biography: map['biography'] as String? ?? '',
      qualifications: List<String>.from(map['qualifications'] as List? ?? []),
      experienceYears: map['experienceYears'] as int? ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: map['totalRatings'] as int? ?? 0,
      totalPatients: map['totalPatients'] as int? ?? 0,
      hospital: map['hospital'] as String? ?? '',
      availableDays: List<String>.from(map['availableDays'] as List? ?? []),
      consultationStartTime: map['consultationStartTime'] as String? ?? '',
      consultationEndTime: map['consultationEndTime'] as String? ?? '',
      consultationFee: (map['consultationFee'] as num?)?.toDouble() ?? 0.0,
      isAvailable: map['isAvailable'] as bool? ?? true,
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      gender: map['gender'] as String?,
      reviews: ((map['reviews'] as List?) ?? [])
          .map((r) => DoctorReview.fromMap(r as Map<String, dynamic>))
          .toList(),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  String toJson() => jsonEncode({
        'id': id,
        'fullName': fullName,
        'specialty': specialty,
        'department': department,
        'imageUrl': imageUrl,
        'biography': biography,
        'qualifications': qualifications,
        'experienceYears': experienceYears,
        'rating': rating,
        'totalRatings': totalRatings,
        'totalPatients': totalPatients,
        'hospital': hospital,
        'availableDays': availableDays,
        'consultationStartTime': consultationStartTime,
        'consultationEndTime': consultationEndTime,
        'consultationFee': consultationFee,
        'isAvailable': isAvailable,
        'email': email,
        'phone': phone,
        'gender': gender,
        'reviews': reviews.map((r) => r.toMap()).toList(),
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      });

  factory DoctorModel.fromJson(String source) {
    final map = jsonDecode(source) as Map<String, dynamic>;
    return DoctorModel(
      id: map['id'] as String,
      fullName: map['fullName'] as String,
      specialty: map['specialty'] as String,
      department: map['department'] as String,
      imageUrl: map['imageUrl'] as String? ?? '',
      biography: map['biography'] as String? ?? '',
      qualifications: List<String>.from(map['qualifications'] as List? ?? []),
      experienceYears: map['experienceYears'] as int? ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: map['totalRatings'] as int? ?? 0,
      totalPatients: map['totalPatients'] as int? ?? 0,
      hospital: map['hospital'] as String? ?? '',
      availableDays: List<String>.from(map['availableDays'] as List? ?? []),
      consultationStartTime: map['consultationStartTime'] as String? ?? '',
      consultationEndTime: map['consultationEndTime'] as String? ?? '',
      consultationFee: (map['consultationFee'] as num?)?.toDouble() ?? 0.0,
      isAvailable: map['isAvailable'] as bool? ?? true,
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      gender: map['gender'] as String?,
      reviews: ((map['reviews'] as List?) ?? [])
          .map((r) => DoctorReview.fromMap(r as Map<String, dynamic>))
          .toList(),
      createdAt:
          map['createdAt'] != null ? DateTime.parse(map['createdAt'] as String) : null,
      updatedAt:
          map['updatedAt'] != null ? DateTime.parse(map['updatedAt'] as String) : null,
    );
  }
}
