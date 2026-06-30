import '../../domain/entities/reflection_session.dart';

class ReflectionSessionModel extends ReflectionSession {
  const ReflectionSessionModel({
    required super.id,
    required super.userId,
    required super.questionText,
    required super.topicCategory,
    required super.userResponse,
    super.createdAt,
  });

  factory ReflectionSessionModel.fromJson(Map<String, dynamic> json) {
    return ReflectionSessionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      questionText: json['question_text'] as String,
      topicCategory: json['topic_category'] as String,
      userResponse: json['user_response'] as String,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'user_id': userId,
      'question_text': questionText,
      'topic_category': topicCategory,
      'user_response': userResponse,
    };
    return map;
  }

  factory ReflectionSessionModel.fromEntity(ReflectionSession entity) {
    return ReflectionSessionModel(
      id: entity.id,
      userId: entity.userId,
      questionText: entity.questionText,
      topicCategory: entity.topicCategory,
      userResponse: entity.userResponse,
      createdAt: entity.createdAt,
    );
  }
}
