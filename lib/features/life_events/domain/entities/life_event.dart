import 'package:equatable/equatable.dart';

class LifeEvent extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String category; // 'Education', 'Career', 'Relationship', 'Health', 'Personal Achievement', 'Other'
  final DateTime eventDate;
  final String emotionalImpact; // 'Positive', 'Neutral', 'Negative'
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const LifeEvent({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.category,
    required this.eventDate,
    required this.emotionalImpact,
    this.createdAt,
    this.updatedAt,
  });

  LifeEvent copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    DateTime? eventDate,
    String? emotionalImpact,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LifeEvent(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      eventDate: eventDate ?? this.eventDate,
      emotionalImpact: emotionalImpact ?? this.emotionalImpact,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        category,
        eventDate,
        emotionalImpact,
        createdAt,
        updatedAt,
      ];
}
