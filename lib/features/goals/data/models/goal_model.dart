import '../../domain/entities/goal.dart';

class GoalModel extends Goal {
  const GoalModel({
    required super.id,
    required super.userId,
    required super.title,
    super.description,
    required super.category,
    required super.type,
    required super.startDate,
    required super.targetDate,
    required super.priority,
    required super.progressPercentage,
    required super.status,
    super.notes,
    super.createdAt,
    super.updatedAt,
  });

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String,
      type: json['type'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      targetDate: DateTime.parse(json['target_date'] as String),
      priority: json['priority'] as String,
      progressPercentage: json['progress_percentage'] as int? ?? 0,
      status: json['status'] as String,
      notes: json['notes'] as String?,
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
      'type': type,
      'start_date': startDate.toIso8601String().split('T')[0],
      'target_date': targetDate.toIso8601String().split('T')[0],
      'priority': priority,
      'progress_percentage': progressPercentage,
      'status': status,
      'notes': notes,
    };
    return map;
  }

  factory GoalModel.fromEntity(Goal entity) {
    return GoalModel(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      type: entity.type,
      startDate: entity.startDate,
      targetDate: entity.targetDate,
      priority: entity.priority,
      progressPercentage: entity.progressPercentage,
      status: entity.status,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
