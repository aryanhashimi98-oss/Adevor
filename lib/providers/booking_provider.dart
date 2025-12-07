import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/booking_service.dart';
import '../models/booking_model.dart';

final bookingServiceProvider = Provider<BookingService>((ref) {
  return BookingService();
});

final userBookingsProvider = FutureProvider.family<List<BookingModel>, String>((ref, userId) {
  final service = ref.read(bookingServiceProvider);
  return service.getUserBookings(userId);
});

final professionalBookingsProvider = FutureProvider.family<List<BookingModel>, String>((ref, professionalId) {
  final service = ref.read(bookingServiceProvider);
  return service.getProfessionalBookings(professionalId);
});

final bookingProvider = FutureProvider.family<BookingModel?, String>((ref, bookingId) {
  final service = ref.read(bookingServiceProvider);
  return service.getBookingById(bookingId);
});

