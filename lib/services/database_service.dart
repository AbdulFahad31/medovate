import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/appointment_model.dart';
import '../models/doctor_availability.dart';
import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // ==================== DOCTORS ====================

  // Get all doctors
  Stream<List<UserModel>> getDoctors() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'doctor')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromMap(doc.data()))
            .toList());
  }

  // Search doctors by name or specialization
  Stream<List<UserModel>> searchDoctors(String query) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'doctor')
        .snapshots()
        .map((snapshot) {
      final doctors = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
      
      if (query.isEmpty) return doctors;
      
      return doctors.where((doctor) {
        final name = doctor.name.toLowerCase();
        final specialization = doctor.specialization?.toLowerCase() ?? '';
        final searchQuery = query.toLowerCase();
        return name.contains(searchQuery) || specialization.contains(searchQuery);
      }).toList();
    });
  }

  // Get doctor by ID
  Future<UserModel?> getDoctorById(String doctorId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(doctorId).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching doctor: $e');
    }
  }

  // ==================== APPOINTMENTS ====================

  // Create appointment
  Future<String> createAppointment({
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    String? doctorSpecialization,
    required DateTime appointmentDate,
    required String timeSlot,
    String? reason,
  }) async {
    try {
      final appointmentId = _uuid.v4();
      
      final appointment = AppointmentModel(
        id: appointmentId,
        patientId: patientId,
        doctorId: doctorId,
        patientName: patientName,
        doctorName: doctorName,
        doctorSpecialization: doctorSpecialization,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
        status: AppointmentStatus.scheduled,
        reason: reason,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .set(appointment.toMap());

      return appointmentId;
    } catch (e) {
      throw Exception('Error creating appointment: $e');
    }
  }

  // Get patient appointments
  Stream<List<AppointmentModel>> getPatientAppointments(String patientId) {
    return _firestore
        .collection('appointments')
        .where('patientId', isEqualTo: patientId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data()))
            .toList());
  }

  // Get doctor appointments
  Stream<List<AppointmentModel>> getDoctorAppointments(String doctorId) {
    return _firestore
        .collection('appointments')
        .where('doctorId', isEqualTo: doctorId)
        .orderBy('appointmentDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data()))
            .toList());
  }

  // Get upcoming appointments
  Stream<List<AppointmentModel>> getUpcomingAppointments(String userId, bool isDoctor) {
    final field = isDoctor ? 'doctorId' : 'patientId';
    
    return _firestore
        .collection('appointments')
        .where(field, isEqualTo: userId)
        .where('status', isEqualTo: 'scheduled')
        .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('appointmentDate')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppointmentModel.fromMap(doc.data()))
            .toList());
  }

  // Update appointment status
  Future<void> updateAppointmentStatus({
    required String appointmentId,
    required AppointmentStatus status,
    String? cancelReason,
  }) async {
    try {
      Map<String, dynamic> updates = {
        'status': status.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      };

      if (cancelReason != null) {
        updates['cancelReason'] = cancelReason;
      }

      await _firestore
          .collection('appointments')
          .doc(appointmentId)
          .update(updates);
    } catch (e) {
      throw Exception('Error updating appointment: $e');
    }
  }

  // Reschedule appointment
  Future<void> rescheduleAppointment({
    required String appointmentId,
    required DateTime newDate,
    required String newTimeSlot,
  }) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).update({
        'appointmentDate': Timestamp.fromDate(newDate),
        'timeSlot': newTimeSlot,
        'status': AppointmentStatus.rescheduled.toString().split('.').last,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Error rescheduling appointment: $e');
    }
  }

  // ==================== DOCTOR AVAILABILITY ====================

  // Set doctor availability
  Future<void> setDoctorAvailability({
    required String doctorId,
    required DateTime date,
    required List<TimeSlot> timeSlots,
  }) async {
    try {
      final availabilityId = '${doctorId}_${date.toIso8601String().split('T')[0]}';
      
      final availability = DoctorAvailability(
        id: availabilityId,
        doctorId: doctorId,
        date: date,
        timeSlots: timeSlots,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('doctor_availability')
          .doc(availabilityId)
          .set(availability.toMap());
    } catch (e) {
      throw Exception('Error setting availability: $e');
    }
  }

  // Get doctor availability for a specific date
  Future<DoctorAvailability?> getDoctorAvailability({
    required String doctorId,
    required DateTime date,
  }) async {
    try {
      final availabilityId = '${doctorId}_${date.toIso8601String().split('T')[0]}';
      
      DocumentSnapshot doc = await _firestore
          .collection('doctor_availability')
          .doc(availabilityId)
          .get();

      if (doc.exists) {
        return DoctorAvailability.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Error fetching availability: $e');
    }
  }

  // Update time slot availability
  Future<void> updateTimeSlotAvailability({
    required String doctorId,
    required DateTime date,
    required String timeSlot,
    required bool isAvailable,
    String? appointmentId,
  }) async {
    try {
      final availabilityId = '${doctorId}_${date.toIso8601String().split('T')[0]}';
      
      DocumentSnapshot doc = await _firestore
          .collection('doctor_availability')
          .doc(availabilityId)
          .get();

      if (doc.exists) {
        DoctorAvailability availability = DoctorAvailability.fromMap(
          doc.data() as Map<String, dynamic>
        );

        // Update the specific time slot
        List<TimeSlot> updatedSlots = availability.timeSlots.map((slot) {
          if (slot.formattedSlot == timeSlot) {
            return slot.copyWith(
              isAvailable: isAvailable,
              appointmentId: appointmentId,
            );
          }
          return slot;
        }).toList();

        await _firestore
            .collection('doctor_availability')
            .doc(availabilityId)
            .update({
          'timeSlots': updatedSlots.map((slot) => slot.toMap()).toList(),
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw Exception('Error updating time slot: $e');
    }
  }

  // Get doctor's availability for a date range
  Stream<List<DoctorAvailability>> getDoctorAvailabilityRange({
    required String doctorId,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return _firestore
        .collection('doctor_availability')
        .where('doctorId', isEqualTo: doctorId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => DoctorAvailability.fromMap(doc.data()))
            .toList());
  }
}
