class AppConstants {
  // App Info
  static const String appName = 'Medovate';
  static const String appTagline = 'Your Health, Our Priority';
  
  // Time Slots (30-minute intervals)
  static const List<String> defaultTimeSlots = [
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '12:30 PM',
    '02:00 PM',
    '02:30 PM',
    '03:00 PM',
    '03:30 PM',
    '04:00 PM',
    '04:30 PM',
    '05:00 PM',
    '05:30 PM',
    '06:00 PM',
    '06:30 PM',
  ];

  // Medical Specializations
  static const List<String> specializations = [
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedic',
    'Neurologist',
    'Gynecologist',
    'Psychiatrist',
    'Dentist',
    'ENT Specialist',
    'Ophthalmologist',
    'Urologist',
    'Gastroenterologist',
    'Pulmonologist',
    'Endocrinologist',
  ];

  // Appointment Status Messages
  static const Map<String, String> appointmentStatusMessages = {
    'scheduled': 'Your appointment is confirmed',
    'completed': 'Appointment completed',
    'cancelled': 'Appointment cancelled',
    'rescheduled': 'Appointment rescheduled',
  };

  // Error Messages
  static const String networkError = 'Please check your internet connection';
  static const String genericError = 'Something went wrong. Please try again';
  static const String authError = 'Authentication failed. Please try again';
  
  // Success Messages
  static const String appointmentBooked = 'Appointment booked successfully!';
  static const String appointmentCancelled = 'Appointment cancelled successfully';
  static const String appointmentRescheduled = 'Appointment rescheduled successfully';
  static const String profileUpdated = 'Profile updated successfully';
  static const String messageSent = 'Message sent';

  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String emailInvalid = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordTooShort = 'Password must be at least 6 characters';
  static const String nameRequired = 'Name is required';
  static const String phoneRequired = 'Phone number is required';
  static const String phoneInvalid = 'Please enter a valid phone number';

  // Date & Time Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String timeFormat = 'hh:mm a';
  static const String dateTimeFormat = 'MMM dd, yyyy - hh:mm a';

  // Pagination
  static const int itemsPerPage = 20;

  // Image Constraints
  static const int maxImageSizeMB = 5;
  static const int imageQuality = 85;

  // Notification Settings
  static const int reminderHoursBefore = 2;
  static const int reminderMinutesBefore = 30;
}
