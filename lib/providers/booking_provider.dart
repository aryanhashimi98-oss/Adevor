import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/booking_service.dart';
import '../models/booking_model.dart';
import 'availability_provider.dart';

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

/// Provider for creating a booking (invalidates availability and booking lists)
final createBookingProvider = FutureProvider.family<BookingModel, BookingModel>((ref, booking) async {
  final service = ref.read(bookingServiceProvider);
  final createdBooking = await service.createBooking(booking);
  
  // Invalidate availability providers to refresh available slots
  ref.invalidate(professionalAvailabilityProvider(booking.professionalId));
  ref.invalidate(availableSlotsProvider);
  
  // Invalidate booking list providers to refresh UI
  ref.invalidate(userBookingsProvider(booking.userId));
  ref.invalidate(professionalBookingsProvider(booking.professionalId));
  
  return createdBooking;
});

