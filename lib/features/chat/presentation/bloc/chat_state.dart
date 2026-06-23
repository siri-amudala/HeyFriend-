import 'package:equatable/equatable.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import 'chat_event.dart';

abstract class ChatState extends Equatable {
  const ChatState();
  
  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final Conversation conversation;
  final List<Message> messages;

  const ChatLoaded({required this.conversation, required this.messages});

  @override
  List<Object?> get props => [conversation, messages];
  
  ChatLoaded copyWith({
    Conversation? conversation,
    List<Message>? messages,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
    );
  }
}

class ChatError extends ChatState {
  final String message;
  final ChatEvent? retryEvent;
  final Conversation? conversation;
  final List<Message>? messages;

  const ChatError({
    required this.message, 
    this.retryEvent,
    this.conversation,
    this.messages,
  });

  @override
  List<Object?> get props => [message, retryEvent, conversation, messages];
}

class ChatRecording extends ChatState {
  final Conversation conversation;
  final List<Message> messages;

  const ChatRecording({required this.conversation, required this.messages});

  @override
  List<Object?> get props => [conversation, messages];
}

class ChatSending extends ChatState {
  final Conversation conversation;
  final List<Message> messages;

  const ChatSending({required this.conversation, required this.messages});

  @override
  List<Object?> get props => [conversation, messages];
}

class ChatTranscribing extends ChatState {
  final Conversation conversation;
  final List<Message> messages;

  const ChatTranscribing({required this.conversation, required this.messages});

  @override
  List<Object?> get props => [conversation, messages];
}

class ChatGenerating extends ChatState {
  final Conversation conversation;
  final List<Message> messages;

  const ChatGenerating({required this.conversation, required this.messages});

  @override
  List<Object?> get props => [conversation, messages];
}
