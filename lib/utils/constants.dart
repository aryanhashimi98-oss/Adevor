/// App constants
class AppConstants {
  // Categories
  static const List<String> categories = [
    'Electrical',
    'Plumbing',
    'HVAC',
    'Architecture',
    'Carpentry',
    'Flooring',
    'Painting',
    'Roofing',
    'General Contractor',
    'Interior Design',
  ];

  // Request statuses
  static const String statusOpen = 'open';
  static const String statusBooked = 'booked';
  static const String statusCompleted = 'completed';

  // Booking statuses
  static const String bookingPending = 'pending';
  static const String bookingConfirmed = 'confirmed';
  static const String bookingCompleted = 'completed';

  // Storage buckets
  static const String avatarsBucket = 'avatars';
  static const String requestPhotosBucket = 'request-photos';

  // Colors
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFF03A9F4;
  static const int accentColor = 0xFF00BCD4;
}

