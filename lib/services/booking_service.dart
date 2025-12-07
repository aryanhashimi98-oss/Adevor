import '../models/booking_model.dart';
import 'supabase_service.dart';

/// Service for managing bookings
class BookingService {
  /// Create a new booking
  Future<BookingModel> createBooking(BookingModel booking) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final response = await _supabase
        .from('bookings')
        .insert(booking.toJson())
        .select()
        .single();

    return BookingModel.fromJson(response);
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

