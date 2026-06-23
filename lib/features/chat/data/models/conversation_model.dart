import '../../domain/entities/conversation.dart';

class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.userId,
    super.summary,
    super.overallEmotionalState,
    required super.createdAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'],
      userId: json['user_id'],
      summary: json['summary'],
      overallEmotionalState: json['overall_emotional_state'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'summary': summary,
      'overall_emotional_state': overallEmotionalState,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ConversationModel.fromEntity(Conversation entity) {
    return ConversationModel(
      id: entity.id,
      userId: entity.userId,
      summary: entity.summary,
      overallEmotionalState: entity.overallEmotionalState,
      createdAt: entity.createdAt,
    );
  }
}
