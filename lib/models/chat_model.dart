import 'package:json_annotation/json_annotation.dart';

part 'chat_model.g.dart';

@JsonSerializable()
class ChatModel {
  final String id;
  @JsonKey(name: 'user1_id')
  final String user1Id;
  @JsonKey(name: 'user2_id')
  final String user2Id;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  ChatModel({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatModelToJson(this);
}

