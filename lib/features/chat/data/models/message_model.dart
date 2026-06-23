import '../../domain/entities/message.dart';

class MessageModel extends Message {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.userId,
    required super.sender,
    super.text,
    super.audioUrl,
    required super.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      conversationId: json['conversation_id'],
      userId: json['user_id'],
      sender: json['sender'] == 'ai' ? SenderType.ai : SenderType.user,
      text: json['message_text'],
      audioUrl: json['audio_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'user_id': userId,
      'sender': sender == SenderType.ai ? 'ai' : 'user',
      'message_text': text,
      'audio_url': audioUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MessageModel.fromEntity(Message entity) {
    return MessageModel(
      id: entity.id,
      conversationId: entity.conversationId,
      userId: entity.userId,
      sender: entity.sender,
      text: entity.text,
      audioUrl: entity.audioUrl,
      createdAt: entity.createdAt,
    );
  }
}
