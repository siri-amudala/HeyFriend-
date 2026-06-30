import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class StartConversation extends ChatEvent {
  final String userId;

  const StartConversation({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadConversation extends ChatEvent {
  final String conversationId;

  const LoadConversation({required this.conversationId});

  @override
  List<Object?> get props => [conversationId];
}

class StartRecording extends ChatEvent {}

class StopRecording extends ChatEvent {}

class CancelRecording extends ChatEvent {}

class SendVoiceMessage extends ChatEvent {
  final String filePath;

  const SendVoiceMessage({required this.filePath});

  @override
  List<Object?> get props => [filePath];
}

class PlayAudio extends ChatEvent {
  final String audioUrl;

  const PlayAudio({required this.audioUrl});

  @override
  List<Object?> get props => [audioUrl];
}

class StopAudio extends ChatEvent {}

class ExtractMemoriesAndSummarize extends ChatEvent {
  final String userId;
  final String conversationId;

  const ExtractMemoriesAndSummarize({
    required this.userId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [userId, conversationId];
}

class ToggleReverseTalkMode extends ChatEvent {}

