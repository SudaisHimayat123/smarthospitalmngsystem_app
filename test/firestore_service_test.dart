import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospitalmng_system/models/doctor_model.dart';
import 'package:hospitalmng_system/services/firestore_service.dart';

void main() {
  group('FirestoreService', () {
    test('saves and retrieves a doctor profile', () async {
      final fakeFirestore = FakeFirebaseFirestore();
      final service = FirestoreService(firestore: fakeFirestore);

      final doctor = DoctorModel(
        id: 'doc_test_1',
        fullName: 'Dr. Amina Khan',
        specialty: 'Cardiologist',
        department: 'Cardiology',
        imageUrl: 'https://example.com/doctor.png',
        biography: 'Experienced cardiologist',
        qualifications: ['MBBS'],
        experienceYears: 10,
        rating: 4.8,
        totalRatings: 120,
        totalPatients: 500,
        hospital: 'MediCare Hospital',
        availableDays: ['Mon', 'Wed'],
        consultationStartTime: '09:00 AM',
        consultationEndTime: '05:00 PM',
        consultationFee: 2500,
        isAvailable: true,
        email: 'amina@example.com',
        phone: '+92-300-1234567',
        reviews: const [],
      );

      await service.saveDoctor(doctor);
      final fetchedDoctor = await service.getDoctor(doctor.id);

      expect(fetchedDoctor, isNotNull);
      expect(fetchedDoctor!.fullName, doctor.fullName);
      expect(fetchedDoctor.specialty, doctor.specialty);
    });
  });
}
