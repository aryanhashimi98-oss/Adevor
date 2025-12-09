import '../models/availability_model.dart';
import 'supabase_service.dart';

/// Service for managing professional availability
class AvailabilityService {
  /// Create a new availability slot
  /// Throws an error if the slot overlaps with existing slots
  Future<AvailabilityModel> createAvailability(AvailabilityModel availability) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    // Validate time order
    if (availability.endTime.isBefore(availability.startTime) ||
        availability.endTime.isAtSameMomentAs(availability.startTime)) {
      throw ArgumentError('End time must be after start time');
    }

    // Check for overlaps (database trigger will also check, but we check here for better error messages)
    final overlapping = await checkOverlaps(
      availability.professionalId,
      availability.startTime,
      availability.endTime,
    );
    if (overlapping.isNotEmpty) {
      throw StateError('Availability slot overlaps with existing slots');
    }

    final response = await _supabase
        .from('availability')
        .insert(availability.toJson())
        .select()
        .single();

    return AvailabilityModel.fromJson(response);
  }

  /// Get all availability slots for a professional
  Future<List<AvailabilityModel>> getProfessionalAvailability(String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      final response = await _supabase
          .from('availability')
          .select()
          .eq('professional_id', professionalId)
          .order('start_time', ascending: true);

      return (response as List)
          .map((json) => AvailabilityModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get available time slots for a professional, excluding booked times
  /// Uses the database function for efficient querying
  Future<List<AvailabilityModel>> getAvailableSlots({
    required String professionalId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      // Use the database function to get available slots
      final response = await _supabase.rpc(
        'get_available_slots',
        params: {
          'p_professional_id': professionalId,
          'p_start_date': startDate.toIso8601String(),
          'p_end_date': endDate.toIso8601String(),
        },
      );

      return (response as List)
          .map((json) => AvailabilityModel.fromJson({
                'id': json['slot_id'],
                'professional_id': professionalId,
                'start_time': json['start_time'],
                'end_time': json['end_time'],
                'created_at': json['start_time'], // Use start_time as fallback
              }))
          .toList();
    } catch (e) {
      // Fallback to manual filtering if function doesn't exist
      return await _getAvailableSlotsManual(professionalId, startDate, endDate);
    }
  }

  /// Manual fallback method to get available slots
  Future<List<AvailabilityModel>> _getAvailableSlotsManual(
    String professionalId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      // Get all availability slots
      final availability = await getProfessionalAvailability(professionalId);

      // Get all bookings for this professional
      final bookingsResponse = await _supabase
          .from('bookings')
          .select('selected_time, duration')
          .eq('professional_id', professionalId)
          .or('status.eq.pending,status.eq.confirmed')
          .gte('selected_time', startDate.toIso8601String())
          .lt('selected_time', endDate.toIso8601String());

      final bookings = (bookingsResponse as List).map((b) => {
        'start': DateTime.parse(b['selected_time']),
        'end': DateTime.parse(b['selected_time']).add(Duration(minutes: b['duration'])),
      }).toList();

      // Filter out availability slots that overlap with bookings
      final available = availability.where((slot) {
        return !bookings.any((booking) {
          final bookingStart = booking['start'] as DateTime;
          final bookingEnd = booking['end'] as DateTime;
          return slot.startTime.isBefore(bookingEnd) && slot.endTime.isAfter(bookingStart);
        });
      }).toList();

      // Filter by date range
      return available.where((slot) {
        return (slot.startTime.isAfter(startDate) || slot.startTime.isAtSameMomentAs(startDate)) &&
               (slot.endTime.isBefore(endDate) || slot.endTime.isAtSameMomentAs(endDate));
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Check if a time range overlaps with existing availability
  Future<List<AvailabilityModel>> checkOverlaps(
    String professionalId,
    DateTime startTime,
    DateTime endTime,
    {String? excludeId}
  ) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];

    try {
      var query = _supabase
          .from('availability')
          .select()
          .eq('professional_id', professionalId)
          .or('start_time.lte.$startTime,end_time.gt.$startTime,start_time.lt.$endTime,end_time.gte.$endTime,start_time.gte.$startTime,end_time.lte.$endTime');

      if (excludeId != null) {
        query = query.neq('id', excludeId);
      }

      final response = await query;

      return (response as List)
          .map((json) => AvailabilityModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Update an availability slot
  Future<AvailabilityModel> updateAvailability(AvailabilityModel availability) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');

    // Check for overlaps excluding current slot
    final overlapping = await checkOverlaps(
      availability.professionalId,
      availability.startTime,
      availability.endTime,
      excludeId: availability.id,
    );
    if (overlapping.isNotEmpty) {
      throw StateError('Updated availability slot overlaps with existing slots');
    }

    final response = await _supabase
        .from('availability')
        .update({
          'start_time': availability.startTime.toIso8601String(),
          'end_time': availability.endTime.toIso8601String(),
        })
        .eq('id', availability.id)
        .select()
        .single();

    return AvailabilityModel.fromJson(response);
  }

  /// Delete an availability slot
  Future<void> deleteAvailability(String availabilityId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return;

    await _supabase.from('availability').delete().eq('id', availabilityId);
  }

  /// Delete all availability for a professional
  Future<void> deleteProfessionalAvailability(String professionalId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return;

    await _supabase.from('availability').delete().eq('professional_id', professionalId);
  }

  /// Split availability slot when a booking is made
  /// Returns remaining availability slots (if any)
  Future<List<AvailabilityModel>> splitAvailabilityForBooking({
    required String professionalId,
    required DateTime bookingStart,
    required int durationMinutes,
  }) async {
    final bookingEnd = bookingStart.add(Duration(minutes: durationMinutes));
    final allAvailability = await getProfessionalAvailability(professionalId);

    final affectedSlots = allAvailability.where((slot) {
      return slot.overlapsWithTimeRange(bookingStart, bookingEnd);
    }).toList();

    final newSlots = <AvailabilityModel>[];

    for (final slot in affectedSlots) {
      // Delete the original slot
      await deleteAvailability(slot.id);

      // Create new slots for remaining time
      // Before booking
      if (slot.startTime.isBefore(bookingStart)) {
        final beforeSlot = slot.copyWith(
          id: '', // Will be generated by database
          endTime: bookingStart,
        );
        if (beforeSlot.durationInMinutes > 0) {
          newSlots.add(await createAvailability(beforeSlot));
        }
      }

      // After booking
      if (slot.endTime.isAfter(bookingEnd)) {
        final afterSlot = slot.copyWith(
          id: '', // Will be generated by database
          startTime: bookingEnd,
        );
        if (afterSlot.durationInMinutes > 0) {
          newSlots.add(await createAvailability(afterSlot));
        }
      }
    }

    return newSlots;
  }
}

