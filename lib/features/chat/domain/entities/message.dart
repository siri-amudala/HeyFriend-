import 'package:equatable/equatable.dart';

enum SenderType { user, ai }

class Message extends Equatable {
  final String id;
  final String conversationId;
  final String userId;
  final SenderType sender;
  final String? text;
  final String? audioUrl;
  final DateTime createdAt;

  const Message({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.sender,
    this.text,
    this.audioUrl,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, conversationId, userId, sender, text, audioUrl, createdAt];
}
