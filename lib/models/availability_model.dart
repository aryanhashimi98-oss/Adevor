import 'package:json_annotation/json_annotation.dart';

part 'availability_model.g.dart';

@JsonSerializable()
class AvailabilityModel {
  final String id;
  @JsonKey(name: 'professional_id')
  final String professionalId;
  @JsonKey(name: 'start_time')
  final DateTime startTime;
  @JsonKey(name: 'end_time')
  final DateTime endTime;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  AvailabilityModel({
    required this.id,
    required this.professionalId,
    required this.startTime,
    required this.endTime,
    required this.createdAt,
  });

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) =>
      _$AvailabilityModelFromJson(json);

  Map<String, dynamic> toJson() => _$AvailabilityModelToJson(this);

  AvailabilityModel copyWith({
    String? id,
    String? professionalId,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? createdAt,
  }) {
    return AvailabilityModel(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if this availability overlaps with another
  bool overlapsWith(AvailabilityModel other) {
    return startTime.isBefore(other.endTime) && endTime.isAfter(other.startTime);
  }

  /// Check if a time range overlaps with this availability
  bool overlapsWithTimeRange(DateTime start, DateTime end) {
    return startTime.isBefore(end) && endTime.isAfter(start);
  }

  /// Get duration in minutes
  int get durationInMinutes {
    return endTime.difference(startTime).inMinutes;
  }

  /// Check if a booking time fits within this availability
  bool canAccommodateBooking(DateTime bookingStart, int durationMinutes) {
    final bookingEnd = bookingStart.add(Duration(minutes: durationMinutes));
    return (bookingStart.isAfter(startTime) || bookingStart.isAtSameMomentAs(startTime)) &&
           (bookingEnd.isBefore(endTime) || bookingEnd.isAtSameMomentAs(endTime));
  }
}

