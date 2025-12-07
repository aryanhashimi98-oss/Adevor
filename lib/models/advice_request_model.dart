import 'package:json_annotation/json_annotation.dart';

part 'advice_request_model.g.dart';

enum RequestStatus {
  @JsonValue('open')
  open,
  @JsonValue('booked')
  booked,
  @JsonValue('completed')
  completed,
}

@JsonSerializable()
class AdviceRequestModel {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  final String title;
  final String description;
  final String category;
  final String? address;
  final RequestStatus status;
  @JsonKey(name: 'photos')
  final List<String>? photos;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  AdviceRequestModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    this.address,
    this.status = RequestStatus.open,
    this.photos,
    required this.createdAt,
  });

  factory AdviceRequestModel.fromJson(Map<String, dynamic> json) =>
      _$AdviceRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$AdviceRequestModelToJson(this);

  AdviceRequestModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    String? address,
    RequestStatus? status,
    List<String>? photos,
    DateTime? createdAt,
  }) {
    return AdviceRequestModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      address: address ?? this.address,
      status: status ?? this.status,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

