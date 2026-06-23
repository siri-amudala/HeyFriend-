import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/audio_player_manager.dart';
import '../../../../core/services/audio_recording_service.dart';
import '../../../../core/services/chat_service.dart';
import '../../../../core/services/prompt_manager.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/services/memory_service.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/usecases/get_profile_usecase.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../../memory/domain/repositories/memory_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import 'package:uuid/uuid.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository chatRepository;
  final AudioRecordingService audioRecordingService;
  final AudioPlayerManager audioPlayerManager;
  final ChatService chatService;
  final PromptManager promptManager;
  final GetProfileUseCase getProfileUseCase;
  final TtsService ttsService;
  final MemoryRepository memoryRepository;
  final MemoryService memoryService;

  ChatBloc({
    required this.chatRepository,
    required this.audioRecordingService,
    required this.audioPlayerManager,
    required this.chatService,
    required this.promptManager,
    required this.getProfileUseCase,
    required this.ttsService,
    required this.memoryRepository,
    required this.memoryService,
  }) : super(ChatInitial()) {
    on<StartConversation>(_onStartConversation);
    on<LoadConversation>(_onLoadConversation);
    on<StartRecording>(_onStartRecording);
    on<StopRecording>(_onStopRecording);
    on<CancelRecording>(_onCancelRecording);
    on<SendVoiceMessage>(_onSendVoiceMessage);
    on<PlayAudio>(_onPlayAudio);
    on<StopAudio>(_onStopAudio);
    on<ExtractMemoriesAndSummarize>(_onExtractMemoriesAndSummarize);
  }

  Future<void> _onStartConversation(StartConversation event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    final result = await chatRepository.createConversation(event.userId);
    result.fold(
      (failure) => emit(ChatError(message: failure.message)),
      (conversation) => emit(ChatLoaded(conversation: conversation, messages: const [])),
    );
  }

  Future<void> _onLoadConversation(LoadConversation event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    final convResult = await chatRepository.getConversation(event.conversationId);
    
    await convResult.fold(
      (failure) async => emit(ChatError(message: failure.message)),
      (conversation) async {
        final msgsResult = await chatRepository.getConversationMessages(event.conversationId);
        msgsResult.fold(
          (failure) => emit(ChatError(message: failure.message)),
          (messages) => emit(ChatLoaded(conversation: conversation, messages: messages)),
        );
      },
    );
  }

  Future<void> _onStartRecording(StartRecording event, Emitter<ChatState> emit) async {
    Conversation? conversation;
    List<Message>? messages;

    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      conversation = currentState.conversation;
      messages = currentState.messages;
    } else if (state is ChatError) {
      final currentState = state as ChatError;
      conversation = currentState.conversation;
      messages = currentState.messages;
    }

    if (conversation != null && messages != null) {
      try {
        await audioRecordingService.startRecording();
        emit(ChatRecording(
          conversation: conversation,
          messages: messages,
        ));
      } catch (e) {
        emit(ChatError(
          message: 'Failed to start recording: ${e.toString()}',
          conversation: conversation,
          messages: messages,
        ));
      }
    }
  }

  Future<void> _onStopRecording(StopRecording event, Emitter<ChatState> emit) async {
    if (state is ChatRecording) {
      final currentState = state as ChatRecording;
      try {
        final filePath = await audioRecordingService.stopRecording();
        if (filePath != null) {
          emit(ChatLoaded(
            conversation: currentState.conversation,
            messages: currentState.messages,
          ));
          add(SendVoiceMessage(filePath: filePath));
        } else {
          emit(ChatLoaded(
            conversation: currentState.conversation,
            messages: currentState.messages,
          ));
        }
      } catch (e) {
        emit(ChatError(message: 'Failed to stop recording: ${e.toString()}'));
      }
    }
  }

  Future<void> _onCancelRecording(CancelRecording event, Emitter<ChatState> emit) async {
    if (state is ChatRecording) {
      final currentState = state as ChatRecording;
      await audioRecordingService.cancelRecording();
      emit(ChatLoaded(
        conversation: currentState.conversation,
        messages: currentState.messages,
      ));
    }
  }

  Future<void> _onSendVoiceMessage(SendVoiceMessage event, Emitter<ChatState> emit) async {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      
      // Step 1: Transcribe Audio
      emit(ChatTranscribing(
        conversation: currentState.conversation,
        messages: currentState.messages,
      ));

      final transcriptionResult = await chatRepository.transcribeAudio(event.filePath);

      await transcriptionResult.fold(
        (failure) async {
          emit(ChatError(
            message: failure.message,
            retryEvent: event,
            conversation: currentState.conversation,
            messages: currentState.messages,
          ));
        },
        (transcribedText) async {
          // Step 2: Upload Audio
          emit(ChatSending(
            conversation: currentState.conversation,
            messages: currentState.messages,
          ));

          final uploadResult = await chatRepository.uploadAudio(
            event.filePath,
            currentState.conversation.userId,
            currentState.conversation.id,
          );

          await uploadResult.fold(
            (failure) async {
              emit(ChatError(
                message: failure.message,
                retryEvent: event,
                conversation: currentState.conversation,
                messages: currentState.messages,
              ));
            },
            (audioUrl) async {
              // Create message with both audio URL and transcribed text
              final message = Message(
                id: const Uuid().v4(),
                conversationId: currentState.conversation.id,
                userId: currentState.conversation.userId,
                sender: SenderType.user,
                text: transcribedText,
                audioUrl: audioUrl,
                createdAt: DateTime.now(),
              );

              final msgResult = await chatRepository.addMessage(message);
              await msgResult.fold(
                (failure) async {
                  emit(ChatError(
                    message: failure.message,
                    retryEvent: event,
                    conversation: currentState.conversation,
                    messages: currentState.messages,
                  ));
                },
                (savedMessage) async {
                  final newMessages = List<Message>.from(currentState.messages)..add(savedMessage);
                  emit(ChatLoaded(
                    conversation: currentState.conversation,
                    messages: newMessages,
                  ));
                  
                  // Emit ChatGenerating to indicate Gemini is generating a response
                  emit(ChatGenerating(
                    conversation: currentState.conversation,
                    messages: newMessages,
                  ));

                  // Get User Profile context
                  final profileResult = await getProfileUseCase();
                  UserProfile? userProfile;
                  profileResult.fold(
                    (failure) => null, 
                    (profile) => userProfile = profile,
                  );

                  // Get User Memories context
                  final memoriesResult = await memoryRepository.getUserMemories(currentState.conversation.userId);
                  var userMemories = memoriesResult.getOrElse(() => []);

                  // Construct dynamic system prompt
                  final systemPrompt = promptManager.getSystemPrompt(
                    userProfile: userProfile,
                    userMemories: userMemories,
                  );

                  try {
                    // Prepare message history (exclude the newly added message)
                    final fullHistory = List<Message>.from(newMessages)..removeLast();
                    
                    // Token Optimization: Send only the last 10 messages for context
                    final history = fullHistory.length > 10 ? fullHistory.sublist(fullHistory.length - 10) : fullHistory;
                    
                    // Generate AI reply using Gemini 2.5 Flash
                    final aiText = await chatService.generateReply(
                      systemPrompt: systemPrompt,
                      history: history,
                      currentMessageText: transcribedText,
                    );

                    // Generate TTS first
                    final aiAudioPath = await ttsService.generateSpeech(aiText);
                    String? finalAudioUrl;
                    
                    if (aiAudioPath != null) {
                      final aiUploadResult = await chatRepository.uploadAudio(
                        aiAudioPath,
                        currentState.conversation.userId,
                        currentState.conversation.id,
                      );

                      aiUploadResult.fold(
                        (failure) => null, // Just ignore upload failure, proceed with saving text
                        (aiAudioUrl) {
                          finalAudioUrl = aiAudioUrl;
                          audioPlayerManager.playSpeech(aiAudioPath); // Auto-play
                        },
                      );
                    }

                    // Save AI Message to DB with audioUrl
                    final aiMessage = Message(
                      id: const Uuid().v4(),
                      conversationId: currentState.conversation.id,
                      userId: currentState.conversation.userId,
                      sender: SenderType.ai,
                      text: aiText,
                      audioUrl: finalAudioUrl,
                      createdAt: DateTime.now(),
                    );

                    final aiSaveResult = await chatRepository.addMessage(aiMessage);
                    aiSaveResult.fold(
                      (failure) => emit(ChatError(
                        message: failure.message,
                        conversation: currentState.conversation,
                        messages: newMessages,
                      )),
                      (savedAiMessage) {
                        final updatedMessages = List<Message>.from(newMessages)..add(savedAiMessage);
                        emit(ChatLoaded(
                          conversation: currentState.conversation,
                          messages: updatedMessages,
                        ));

                        // Trigger async memory extraction
                        add(ExtractMemoriesAndSummarize(
                          userId: currentState.conversation.userId,
                          conversationId: currentState.conversation.id,
                        ));
                      },
                    );
                  } catch (e) {
                    emit(ChatError(
                      message: 'AI error: ${e.toString()}',
                      retryEvent: event,
                      conversation: currentState.conversation,
                      messages: newMessages,
                    ));
                  }
                },
              );
            },
          );
        },
      );
    }
  }

  Future<void> _onPlayAudio(PlayAudio event, Emitter<ChatState> emit) async {
    await audioPlayerManager.playAudioUrl(event.audioUrl);
  }

  Future<void> _onStopAudio(StopAudio event, Emitter<ChatState> emit) async {
    await audioPlayerManager.stop();
  }

  Future<void> _onExtractMemoriesAndSummarize(ExtractMemoriesAndSummarize event, Emitter<ChatState> emit) async {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      
      // Get the latest 10 messages to extract memories from
      final recentMessages = currentState.messages.length > 10 
          ? currentState.messages.sublist(currentState.messages.length - 10) 
          : currentState.messages;

      // Extract memories using Gemini
      final newMemories = await memoryService.extractMemories(recentMessages, event.userId);
      
      // Save newly extracted memories to database
      for (final memory in newMemories) {
        await memoryRepository.addMemory(memory);
      }
      
      // Note: Summary generation could also be implemented here to update conversation.summary
    }
  }
}
