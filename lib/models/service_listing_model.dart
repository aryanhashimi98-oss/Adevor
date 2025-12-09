import 'package:json_annotation/json_annotation.dart';

part 'service_listing_model.g.dart';

enum ServiceListingStatus {
  @JsonValue('active')
  active,
  @JsonValue('inactive')
  inactive,
  @JsonValue('sold_out')
  soldOut,
}

enum PriceType {
  @JsonValue('hourly')
  hourly,
  @JsonValue('fixed')
  fixed,
}

@JsonSerializable()
class ServiceListingModel {
  final String id;
  @JsonKey(name: 'professional_id')
  final String professionalId;
  final String title;
  final String description;
  final String category;
  final double price;
  @JsonKey(name: 'price_type')
  final PriceType priceType;
  final int? duration; // in minutes, for fixed price services
  final String? location;
  final List<String>? photos;
  final ServiceListingStatus status;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ServiceListingModel({
    required this.id,
    required this.professionalId,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.priceType = PriceType.hourly,
    this.duration,
    this.location,
    this.photos,
    this.status = ServiceListingStatus.active,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ServiceListingModel.fromJson(Map<String, dynamic> json) =>
      _$ServiceListingModelFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceListingModelToJson(this);

  ServiceListingModel copyWith({
    String? id,
    String? professionalId,
    String? title,
    String? description,
    String? category,
    double? price,
    PriceType? priceType,
    int? duration,
    String? location,
    List<String>? photos,
    ServiceListingStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ServiceListingModel(
      id: id ?? this.id,
      professionalId: professionalId ?? this.professionalId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      priceType: priceType ?? this.priceType,
      duration: duration ?? this.duration,
      location: location ?? this.location,
      photos: photos ?? this.photos,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get formatted price string
  String get formattedPrice {
    if (priceType == PriceType.hourly) {
      return '\$${price.toStringAsFixed(0)}/hour';
    } else {
      return '\$${price.toStringAsFixed(2)}';
    }
  }

  /// Calculate total price for a booking duration
  double calculatePriceForDuration(int durationMinutes) {
    if (priceType == PriceType.fixed) {
      return price;
    } else {
      return (price * durationMinutes / 60);
    }
  }
}


