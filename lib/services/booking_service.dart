import '../models/booking_model.dart';
import 'supabase_service.dart';
import 'availability_service.dart';

/// Service for managing bookings
class BookingService {
  final AvailabilityService _availabilityService = AvailabilityService();

  /// Create a new booking and handle availability
  /// This will automatically split/remove availability slots
  Future<BookingModel> createBooking(BookingModel booking) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    // Verify the time slot is available
    final availableSlots = await _availabilityService.getAvailableSlots(
      professionalId: booking.professionalId,
      startDate: booking.selectedTime,
      endDate: booking.selectedTime.add(Duration(minutes: booking.duration)),
    );

    final bookingEnd = booking.selectedTime.add(Duration(minutes: booking.duration));
    final isAvailable = availableSlots.any((slot) {
      return (slot.startTime.isBefore(booking.selectedTime) || 
             slot.startTime.isAtSameMomentAs(booking.selectedTime)) &&
             (slot.endTime.isAfter(bookingEnd) || 
             slot.endTime.isAtSameMomentAs(bookingEnd));
    });

    if (!isAvailable) {
      throw StateError('Selected time slot is no longer available');
    }

    // Create the booking
    final response = await _supabase
        .from('bookings')
        .insert(booking.toJson())
        .select()
        .single();

    final createdBooking = BookingModel.fromJson(response);

    // Split availability to exclude the booked time
    // Note: We use a filter approach instead of splitting to keep availability intact
    // The get_available_slots function will handle filtering
    // If you prefer splitting, uncomment the line below:
    // await _availabilityService.splitAvailabilityForBooking(
    //   professionalId: booking.professionalId,
    //   bookingStart: booking.selectedTime,
    //   durationMinutes: booking.duration,
    // );

    return createdBooking;
  }

  /// Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return null;
    
    try {
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('id', bookingId)
          .single();

      return BookingModel.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Get bookings for a user
  Future<List<BookingModel>> getUserBookings(String userId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get bookings for a professional
  Future<List<BookingModel>> getProfessionalBookings(
      String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      final response = await _supabase
          .from('bookings')
          .select()
          .eq('professional_id', professionalId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Update booking status
  Future<BookingModel> updateBookingStatus(
    String bookingId,
    BookingStatus status,
  ) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final response = await _supabase
        .from('bookings')
        .update({'status': status.name})
        .eq('id', bookingId)
        .select()
        .single();

    return BookingModel.fromJson(response);
  }

  /// Confirm booking
  Future<BookingModel> confirmBooking(String bookingId) async {
    return updateBookingStatus(bookingId, BookingStatus.confirmed);
  }

  /// Complete booking
  Future<BookingModel> completeBooking(String bookingId) async {
    return updateBookingStatus(bookingId, BookingStatus.completed);
  }
}

