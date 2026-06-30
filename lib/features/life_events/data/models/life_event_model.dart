import '../../domain/entities/life_event.dart';

class LifeEventModel extends LifeEvent {
  const LifeEventModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    required super.category,
    required super.eventDate,
    required super.emotionalImpact,
    super.createdAt,
    super.updatedAt,
  });

  factory LifeEventModel.fromJson(Map<String, dynamic> json) {
    return LifeEventModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String,
      eventDate: DateTime.parse(json['event_date'] as String),
      emotionalImpact: json['emotional_impact'] as String,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'category': category,
      'event_date': eventDate.toIso8601String().split('T')[0],
      'emotional_impact': emotionalImpact,
    };
    return map;
  }

  factory LifeEventModel.fromEntity(LifeEvent entity) {
    return LifeEventModel(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      eventDate: entity.eventDate,
      emotionalImpact: entity.emotionalImpact,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
