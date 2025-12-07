import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String? fullName;
  final String email;
  final String? avatarUrl;
  final String? bio;
  @JsonKey(name: 'skills')
  final List<String>? skills;
  @JsonKey(name: 'is_professional')
  final bool isProfessional;
  @JsonKey(name: 'hourly_rate')
  final double? hourlyRate;
  final String? location;
  final double? rating;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  UserModel({
    required this.id,
    this.fullName,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.skills,
    this.isProfessional = false,
    this.hourlyRate,
    this.location,
    this.rating,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? avatarUrl,
    String? bio,
    List<String>? skills,
    bool? isProfessional,
    double? hourlyRate,
    String? location,
    double? rating,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      isProfessional: isProfessional ?? this.isProfessional,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

