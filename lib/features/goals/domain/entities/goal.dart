import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String category; // 'Academic', 'Career', 'Health', 'Personal Development', 'Other'
  final String type; // 'Short-Term', 'Long-Term'
  final DateTime startDate;
  final DateTime targetDate;
  final String priority; // 'Low', 'Medium', 'High'
  final int progressPercentage; // 0 to 100
  final String status; // 'Not Started', 'In Progress', 'Completed', 'On Hold'
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Goal({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.category,
    required this.type,
    required this.startDate,
    required this.targetDate,
    required this.priority,
    required this.progressPercentage,
    required this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  Goal copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    String? type,
    DateTime? startDate,
    DateTime? targetDate,
    String? priority,
    int? progressPercentage,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      priority: priority ?? this.priority,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      status: status ?? this.status,
      notes: notes ?? this.notes,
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
        type,
        startDate,
        targetDate,
        priority,
        progressPercentage,
        status,
        notes,
        createdAt,
        updatedAt,
      ];
}
