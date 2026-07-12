import 'package:equatable/equatable.dart';

class Conversation extends Equatable {
  final String id;
  final String userId;
  final String? summary;
  final String? overallEmotionalState;
  final DateTime createdAt;

  const Conversation({
    required this.id,
    required this.userId,
    this.summary,
    this.overallEmotionalState,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        summary,
        overallEmotionalState,
        createdAt,
      ];

  Conversation copyWith({
    String? id,
    String? userId,
    String? summary,
    String? overallEmotionalState,
    DateTime? createdAt,
  }) {
    return Conversation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      summary: summary ?? this.summary,
      overallEmotionalState: overallEmotionalState ?? this.overallEmotionalState,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
