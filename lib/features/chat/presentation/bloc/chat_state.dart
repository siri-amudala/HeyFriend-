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
  final bool isReverseTalkMode;

  const ChatLoaded({
    required this.conversation,
    required this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [conversation, messages, isReverseTalkMode];
  
  ChatLoaded copyWith({
    Conversation? conversation,
    List<Message>? messages,
    bool? isReverseTalkMode,
  }) {
    return ChatLoaded(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      isReverseTalkMode: isReverseTalkMode ?? this.isReverseTalkMode,
    );
  }
}

class ChatError extends ChatState {
  final String message;
  final ChatEvent? retryEvent;
  final Conversation? conversation;
  final List<Message>? messages;
  final bool isReverseTalkMode;

  const ChatError({
    required this.message, 
    this.retryEvent,
    this.conversation,
    this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [message, retryEvent, conversation, messages, isReverseTalkMode];
}

class ChatRecording extends ChatState {
  final Conversation conversation;
  final List<Message> messages;
  final bool isReverseTalkMode;

  const ChatRecording({
    required this.conversation,
    required this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [conversation, messages, isReverseTalkMode];
}

class ChatSending extends ChatState {
  final Conversation conversation;
  final List<Message> messages;
  final bool isReverseTalkMode;

  const ChatSending({
    required this.conversation,
    required this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [conversation, messages, isReverseTalkMode];
}

class ChatTranscribing extends ChatState {
  final Conversation conversation;
  final List<Message> messages;
  final bool isReverseTalkMode;

  const ChatTranscribing({
    required this.conversation,
    required this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [conversation, messages, isReverseTalkMode];
}

class ChatGenerating extends ChatState {
  final Conversation conversation;
  final List<Message> messages;
  final bool isReverseTalkMode;

  const ChatGenerating({
    required this.conversation,
    required this.messages,
    this.isReverseTalkMode = false,
  });

  @override
  List<Object?> get props => [conversation, messages, isReverseTalkMode];
}

