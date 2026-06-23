import 'package:equatable/equatable.dart';

enum MemoryType { goal, relationship, preference, event, achievement, other }

class Memory extends Equatable {
  final String id;
  final String userId;
  final String title;
  final MemoryType type;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Memory({
    required this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, userId, title, type, description, createdAt, updatedAt];
}
