import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorAvailability {
  final String id;
  final String doctorId;
  final DateTime date;
  final List<TimeSlot> timeSlots;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DoctorAvailability({
    required this.id,
    required this.doctorId,
    required this.date,
    required this.timeSlots,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctorId': doctorId,
      'date': Timestamp.fromDate(date),
      'timeSlots': timeSlots.map((slot) => slot.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Create from Firestore document
  factory DoctorAvailability.fromMap(Map<String, dynamic> map) {
    return DoctorAvailability(
      id: map['id'] ?? '',
      doctorId: map['doctorId'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      timeSlots: (map['timeSlots'] as List)
          .map((slot) => TimeSlot.fromMap(slot as Map<String, dynamic>))
          .toList(),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Get available time slots
  List<TimeSlot> get availableSlots {
    return timeSlots.where((slot) => slot.isAvailable).toList();
  }
}

class TimeSlot {
  final String startTime; // e.g., "09:00 AM"
  final String endTime;   // e.g., "09:30 AM"
  final bool isAvailable;
  final String? appointmentId;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
    this.appointmentId,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'startTime': startTime,
      'endTime': endTime,
      'isAvailable': isAvailable,
      'appointmentId': appointmentId,
    };
  }

  // Create from Map
  factory TimeSlot.fromMap(Map<String, dynamic> map) {
    return TimeSlot(
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      appointmentId: map['appointmentId'],
    );
  }

  // Get formatted time slot string
  String get formattedSlot => '$startTime - $endTime';

  // Copy with updated fields
  TimeSlot copyWith({
    String? startTime,
    String? endTime,
    bool? isAvailable,
    String? appointmentId,
  }) {
    return TimeSlot(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAvailable: isAvailable ?? this.isAvailable,
      appointmentId: appointmentId ?? this.appointmentId,
    );
  }
}
