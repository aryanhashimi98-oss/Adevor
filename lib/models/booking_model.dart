import 'package:json_annotation/json_annotation.dart';

part 'booking_model.g.dart';

enum BookingStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('confirmed')
  confirmed,
  @JsonValue('completed')
  completed,
}

@JsonSerializable()
class BookingModel {
  final String id;
  @JsonKey(name: 'request_id')
  final String? requestId; // Optional - for backward compatibility
  @JsonKey(name: 'listing_id')
  final String? listingId; // For service listing bookings
  @JsonKey(name: 'professional_id')
  final String professionalId;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'selected_time')
  final DateTime selectedTime;
  final int duration; // in minutes
  final double price;
  final BookingStatus status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  BookingModel({
    required this.id,
    this.requestId,
    this.listingId,
    required this.professionalId,
    required this.userId,
    required this.selectedTime,
    required this.duration,
    required this.price,
    this.status = BookingStatus.pending,
    required this.createdAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);

  BookingModel copyWith({
    String? id,
    String? requestId,
    String? listingId,
    String? professionalId,
    String? userId,
    DateTime? selectedTime,
    int? duration,
    double? price,
    BookingStatus? status,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      listingId: listingId ?? this.listingId,
      professionalId: professionalId ?? this.professionalId,
      userId: userId ?? this.userId,
      selectedTime: selectedTime ?? this.selectedTime,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

