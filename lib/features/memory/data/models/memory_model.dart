import '../../domain/entities/memory.dart';

class MemoryModel extends Memory {
  const MemoryModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.type,
    required super.description,
    required super.createdAt,
    required super.updatedAt,
  });

  factory MemoryModel.fromJson(Map<String, dynamic> json) {
    return MemoryModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      type: _typeFromString(json['type']),
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'type': _typeToString(type),
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory MemoryModel.fromEntity(Memory entity) {
    return MemoryModel(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      type: entity.type,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  static MemoryType _typeFromString(String type) {
    switch (type.toLowerCase()) {
      case 'goal':
        return MemoryType.goal;
      case 'relationship':
        return MemoryType.relationship;
      case 'preference':
        return MemoryType.preference;
      case 'event':
        return MemoryType.event;
      case 'achievement':
        return MemoryType.achievement;
      default:
        return MemoryType.other;
    }
  }

  static String _typeToString(MemoryType type) {
    switch (type) {
      case MemoryType.goal:
        return 'goal';
      case MemoryType.relationship:
        return 'relationship';
      case MemoryType.preference:
        return 'preference';
      case MemoryType.event:
        return 'event';
      case MemoryType.achievement:
        return 'achievement';
      case MemoryType.other:
        return 'other';
    }
  }
}
