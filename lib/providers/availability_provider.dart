import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/availability_service.dart';
import '../models/availability_model.dart';

final availabilityServiceProvider = Provider<AvailabilityService>((ref) {
  return AvailabilityService();
});

/// Provider for professional availability slots
final professionalAvailabilityProvider = FutureProvider.family<List<AvailabilityModel>, String>((ref, professionalId) {
  final service = ref.read(availabilityServiceProvider);
  return service.getProfessionalAvailability(professionalId);
});

/// Provider for available time slots (excluding booked times)
final availableSlotsProvider = FutureProvider.family<List<AvailabilityModel>, AvailableSlotsParams>((ref, params) {
  final service = ref.read(availabilityServiceProvider);
  return service.getAvailableSlots(
    professionalId: params.professionalId,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

/// Parameters for available slots query
class AvailableSlotsParams {
  final String professionalId;
  final DateTime startDate;
  final DateTime endDate;

  AvailableSlotsParams({
    required this.professionalId,
    required this.startDate,
    required this.endDate,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AvailableSlotsParams &&
        other.professionalId == professionalId &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode {
    return Object.hash(professionalId, startDate, endDate);
  }
}

/// Provider for creating availability
final createAvailabilityProvider = FutureProvider.family<AvailabilityModel, AvailabilityModel>((ref, availability) {
  final service = ref.read(availabilityServiceProvider);
  return service.createAvailability(availability);
});

/// Provider for updating availability
final updateAvailabilityProvider = FutureProvider.family<AvailabilityModel, AvailabilityModel>((ref, availability) {
  final service = ref.read(availabilityServiceProvider);
  return service.updateAvailability(availability);
});

/// Provider for deleting availability
final deleteAvailabilityProvider = FutureProvider.family<void, String>((ref, availabilityId) {
  final service = ref.read(availabilityServiceProvider);
  return service.deleteAvailability(availabilityId);
});


