import 'package:equatable/equatable.dart';

class ReflectionSession extends Equatable {
  final String id;
  final String userId;
  final String questionText;
  final String topicCategory;
  final String userResponse;
  final DateTime? createdAt;

  const ReflectionSession({
    required this.id,
    required this.userId,
    required this.questionText,
    required this.topicCategory,
    required this.userResponse,
    this.createdAt,
  });

  ReflectionSession copyWith({
    String? id,
    String? userId,
    String? questionText,
    String? topicCategory,
    String? userResponse,
    DateTime? createdAt,
  }) {
    return ReflectionSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      questionText: questionText ?? this.questionText,
      topicCategory: topicCategory ?? this.topicCategory,
      userResponse: userResponse ?? this.userResponse,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        questionText,
        topicCategory,
        userResponse,
        createdAt,
      ];
}
