import 'package:json_annotation/json_annotation.dart';

part 'professional_model.g.dart';

@JsonSerializable()
class ProfessionalModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final List<String> categories;
  final String? description;
  @JsonKey(name: 'hourly_rate')
  final double hourlyRate;
  @JsonKey(name: 'availability_json')
  final Map<String, dynamic>? availabilityJson;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  ProfessionalModel({
    required this.id,
    required this.userId,
    required this.categories,
    this.description,
    required this.hourlyRate,
    this.availabilityJson,
    required this.createdAt,
  });

  factory ProfessionalModel.fromJson(Map<String, dynamic> json) =>
      _$ProfessionalModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProfessionalModelToJson(this);

  ProfessionalModel copyWith({
    String? id,
    String? userId,
    List<String>? categories,
    String? description,
    double? hourlyRate,
    Map<String, dynamic>? availabilityJson,
    DateTime? createdAt,
  }) {
    return ProfessionalModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categories: categories ?? this.categories,
      description: description ?? this.description,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      availabilityJson: availabilityJson ?? this.availabilityJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

