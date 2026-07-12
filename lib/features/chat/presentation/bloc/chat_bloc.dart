import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/audio_player_manager.dart';
import '../../../../core/services/audio_recording_service.dart';
import '../../../../core/services/chat_service.dart';
import '../../../../core/services/prompt_manager.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/services/memory_service.dart';
import '../../../../core/services/emotion_service.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/domain/usecases/get_profile_usecase.dart';
import '../../domain/entities/message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../../memory/domain/repositories/memory_repository.dart';
import '../../../goals/domain/usecases/get_goals_usecase.dart';
import '../../../life_events/domain/usecases/get_life_events_usecase.dart';
import 'chat_event.dart';
import 'chat_state.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../../../reverse_talk/domain/usecases/save_reflection_session_usecase.dart';
import '../../../../core/services/reflection_categorizer.dart';
import '../../../../core/services/journal_service.dart';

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
  final EmotionService emotionService;
  final GetGoalsUseCase getGoalsUseCase;
  final GetLifeEventsUseCase getLifeEventsUseCase;
  final SaveReflectionSessionUseCase saveReflectionSessionUseCase;
  final ReflectionCategorizer reflectionCategorizer;
  final JournalService journalService;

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
    required this.emotionService,
    required this.getGoalsUseCase,
    required this.getLifeEventsUseCase,
    required this.saveReflectionSessionUseCase,
    required this.reflectionCategorizer,
    required this.journalService,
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
    on<ToggleReverseTalkMode>(_onToggleReverseTalkMode);
  }

  void _onToggleReverseTalkMode(ToggleReverseTalkMode event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      emit(currentState.copyWith(isReverseTalkMode: !currentState.isReverseTalkMode));
    }
  }

  Future<void> _logReflectionSession({
    required String userId,
    required String question,
    required String response,
  }) async {
    try {
      await journalService.processReflectionInteraction(
        userId,
        question,
        response,
      );
      if (kDebugMode) {
        print('Successfully saved reflection session structured journal data');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error logging reflection session: $e');
      }
    }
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
    bool isReverseTalkMode = false;

    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      conversation = currentState.conversation;
      messages = currentState.messages;
      isReverseTalkMode = currentState.isReverseTalkMode;
    } else if (state is ChatError) {
      final currentState = state as ChatError;
      conversation = currentState.conversation;
      messages = currentState.messages;
      isReverseTalkMode = currentState.isReverseTalkMode;
    }

    if (conversation != null && messages != null) {
      try {
        await audioRecordingService.startRecording();
        emit(ChatRecording(
          conversation: conversation,
          messages: messages,
          isReverseTalkMode: isReverseTalkMode,
        ));
      } catch (e) {
        emit(ChatError(
          message: 'Failed to start recording: ${e.toString()}',
          conversation: conversation,
          messages: messages,
          isReverseTalkMode: isReverseTalkMode,
        ));
      }
    }
  }

  Future<void> _onStopRecording(StopRecording event, Emitter<ChatState> emit) async {
    if (state is ChatRecording) {
      final currentState = state as ChatRecording;
      final isReverseTalkMode = currentState.isReverseTalkMode;
      try {
        final filePath = await audioRecordingService.stopRecording();
        if (filePath != null) {
          emit(ChatLoaded(
            conversation: currentState.conversation,
            messages: currentState.messages,
            isReverseTalkMode: isReverseTalkMode,
          ));
          add(SendVoiceMessage(filePath: filePath));
        } else {
          emit(ChatLoaded(
            conversation: currentState.conversation,
            messages: currentState.messages,
            isReverseTalkMode: isReverseTalkMode,
          ));
        }
      } catch (e) {
        emit(ChatError(
          message: 'Failed to stop recording: ${e.toString()}',
          conversation: currentState.conversation,
          messages: currentState.messages,
          isReverseTalkMode: isReverseTalkMode,
        ));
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
        isReverseTalkMode: currentState.isReverseTalkMode,
      ));
    }
  }

  Future<void> _onSendVoiceMessage(SendVoiceMessage event, Emitter<ChatState> emit) async {
    if (state is ChatLoaded) {
      final currentState = state as ChatLoaded;
      final isReverseTalkMode = currentState.isReverseTalkMode;
      
      // Step 1: Transcribe Audio
      emit(ChatTranscribing(
        conversation: currentState.conversation,
        messages: currentState.messages,
        isReverseTalkMode: isReverseTalkMode,
      ));

      final transcriptionResult = await chatRepository.transcribeAudio(event.filePath);

      await transcriptionResult.fold(
        (failure) async {
          emit(ChatError(
            message: failure.message,
            retryEvent: event,
            conversation: currentState.conversation,
            messages: currentState.messages,
            isReverseTalkMode: isReverseTalkMode,
          ));
        },
        (transcribedText) async {
          // Validate transcribed text to filter out empty transcriptions and Whisper silence hallucinations
          final trimmedText = transcribedText.trim();
          final cleanText = trimmedText.toLowerCase().replaceAll(RegExp(r'[.,\/#!$%\^&\*;:{}=\-_`~()?！\s]'), '');
          final isHallucination = cleanText.isEmpty ||
              cleanText == 'thankyou' ||
              cleanText == 'thankyouverymuch' ||
              cleanText == 'thanksforwatching' ||
              cleanText == 'thankyouforwatching' ||
              cleanText == 'thankyousomuch' ||
              cleanText == 'pleasesubscribe' ||
              cleanText == 'subscribe';

          if (isHallucination) {
            emit(ChatError(
              message: 'No speech detected. Please speak louder or check your microphone.',
              conversation: currentState.conversation,
              messages: currentState.messages,
            ));
            return;
          }

          // Step 2: Upload Audio
          emit(ChatSending(
            conversation: currentState.conversation,
            messages: currentState.messages,
            isReverseTalkMode: isReverseTalkMode,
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
                isReverseTalkMode: isReverseTalkMode,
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
                    isReverseTalkMode: isReverseTalkMode,
                  ));
                },
                (savedMessage) async {
                  final newMessages = List<Message>.from(currentState.messages)..add(savedMessage);
                  emit(ChatLoaded(
                    conversation: currentState.conversation,
                    messages: newMessages,
                    isReverseTalkMode: isReverseTalkMode,
                  ));
                  
                  // Emit ChatGenerating to indicate Gemini is generating a response
                  emit(ChatGenerating(
                    conversation: currentState.conversation,
                    messages: newMessages,
                    isReverseTalkMode: isReverseTalkMode,
                  ));

                  if (isReverseTalkMode && currentState.messages.isNotEmpty) {
                    final lastMsg = currentState.messages.last;
                    if (lastMsg.sender == SenderType.ai) {
                      _logReflectionSession(
                        userId: savedMessage.userId,
                        question: lastMsg.text ?? '',
                        response: savedMessage.text ?? '',
                      );
                    }
                  }

                  // Detect user's emotion
                  final emotionResult = await emotionService.detectEmotion(transcribedText);
                  final detectedEmotion = emotionResult['emotion'] ?? 'Neutral';
                  final detectedIntensity = emotionResult['intensity'] ?? 'Low';

                  // Save emotion asynchronously (fire-and-forget)
                  chatRepository.addEmotion(
                    messageId: savedMessage.id,
                    userId: savedMessage.userId,
                    emotion: detectedEmotion,
                    intensity: detectedIntensity,
                  );

                  // Get User Profile context
                  final profileResult = await getProfileUseCase();
                  UserProfile? userProfile;
                  profileResult.fold(
                    (failure) => null, 
                    (profile) => userProfile = profile,
                  );

                  // Get User Memories context (filtered by relevance to current conversation)
                  final memoriesResult = await memoryRepository.getUserMemories(currentState.conversation.userId);
                  final allMemories = memoriesResult.getOrElse(() => []);
                  final userMemories = memoryService.getRelevantMemories(
                    allMemories: allMemories,
                    currentMessage: transcribedText,
                    history: newMessages,
                  );

                  // Get User Goals context
                  final goalsResult = await getGoalsUseCase(currentState.conversation.userId);
                  final userGoals = goalsResult.getOrElse(() => []);

                  // Get User Life Events context
                  final lifeEventsResult = await getLifeEventsUseCase(currentState.conversation.userId);
                  final userLifeEvents = lifeEventsResult.getOrElse(() => []);

                  // Detect user's language based on transcription script
                  String detectedLanguage = 'English';
                  String userLangCode = 'en-US';
                  if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(transcribedText)) {
                    detectedLanguage = 'Telugu';
                    userLangCode = 'te-IN';
                  } else if (RegExp(r'[\u0900-\u097F]').hasMatch(transcribedText)) {
                    detectedLanguage = 'Hindi';
                    userLangCode = 'hi-IN';
                  }

                  // Fetch today's journal summary from daily_journals table
                  final todaySummary = await journalService.getTodayJournalSummary(currentState.conversation.userId);

                  // Construct dynamic system prompt
                  final baseSystemPrompt = promptManager.getSystemPrompt(
                    userProfile: userProfile,
                    userMemories: userMemories,
                    userGoals: userGoals,
                    userLifeEvents: userLifeEvents,
                    currentEmotion: detectedEmotion,
                    currentIntensity: detectedIntensity,
                    conversationSummary: (todaySummary != null && todaySummary.isNotEmpty)
                        ? todaySummary
                        : currentState.conversation.summary,
                  );

                  // Force AI to reply in the detected language with specific rules
                  String languageSpecificRule = '';
                  if (detectedLanguage == 'Telugu') {
                    languageSpecificRule = '- You MUST write your response in very casual, warm, and friendly conversational Telugu as spoken regularly in daily life.\n'
                        '- Use casual pronoun conjugations (e.g., "ఎలా ఉన్నావ్?" instead of formal "ఎలా ఉన్నారు?", "చెప్పు" instead of "చెప్పండి").\n'
                        '- Avoid textbook, literary, or formal standard Telugu words. Use simple, daily words (e.g., "పర్లేదు", "ఏమైంది?", "అవునా", "సరే" naturally).\n'
                        '- Mix in commonly used English words in English script (e.g., "cool", "tension", "happy", "feel", "status") as people naturally do in daily Telugu conversation.\n'
                        '- Keep sentences comforting, deeply conversational, and varied in length.';
                  } else if (detectedLanguage == 'Hindi') {
                    languageSpecificRule = '- You MUST write your response in very casual, warm, and friendly conversational Hindi as spoken in everyday life.\n'
                        '- Use casual, close-friend pronouns (e.g., "क्या चल रहा है?", "कैसे हो?" instead of formal "आप कैसे हैं?").\n'
                        '- Avoid textbook, literary, or formal Hindi vocabulary (e.g., do not use words like "प्रयास", "चिंता", "समस्या"). Use simple daily words (e.g., "कोशिश", "tension", "दिक्कत" naturally).\n'
                        '- Mix in commonly used English words in English script (e.g., "feel", "happy", "cool", "tension", "chill") as people naturally do in day-to-day spoken Hindi.\n'
                        '- Keep sentences comforting, deeply conversational, and varied in length.';
                  } else {
                    languageSpecificRule = '- You MUST write your response entirely in English. Do not mix any Telugu or Hindi words.';
                  }

                  String systemPrompt = '$baseSystemPrompt\n\n';
                  if (isReverseTalkMode) {
                    systemPrompt += 'REVERSE TALK MODE ACTIVE:\n'
                        'Do not offer any direct advice, suggestions, or solutions.\n'
                        'Your sole task is to listen, show empathy, and respond with exactly ONE open-ended reflection question that guides the user to self-reflect and explore their feelings further.\n\n';
                  }

                  systemPrompt += 'CRITICAL LANGUAGE REQUIREMENT:\n'
                      'The user is speaking in $detectedLanguage. You MUST write the `<reply>` block ONLY in $detectedLanguage.\n'
                      '$languageSpecificRule\n'
                      'Ensure the tone sounds like a helpful friend (not a news reader or textbook), keeping the reply warm, natural, and limited to ${isReverseTalkMode ? "exactly 1 open-ended question inside <reply>...</reply>" : "varied length (e.g. 1 to 4 sentences, depending on context) inside <reply>...</reply>"}.\n'
                      'You MUST output BOTH <analysis>...</analysis> and <reply>...</reply> tags.';

                  try {
                    // Prepare message history (exclude the newly added message)
                    final fullHistory = List<Message>.from(newMessages)..removeLast();
                    
                    // Send up to the last 10 messages (5 conversation turns) for optimized context payload
                    final history = fullHistory.length > 10 ? fullHistory.sublist(fullHistory.length - 10) : fullHistory;
                    
                    // Generate AI reply using Gemini 2.5 Flash
                    final aiText = await chatService.generateReply(
                      systemPrompt: systemPrompt,
                      history: history,
                      currentMessageText: transcribedText,
                    );

                    // Generate TTS first with detected language code to select matching voice
                    final aiAudioPath = await ttsService.generateSpeech(
                      aiText,
                      languageCode: userLangCode,
                      emotion: detectedEmotion,
                    );
                    String? finalAudioUrl;
                    
                    if (aiAudioPath != null) {
                      // Play the audio immediately for the user (avoids upload delays/failures blocking playback)
                      audioPlayerManager.playSpeech(aiAudioPath);

                      // Upload audio to remote storage in parallel
                      final aiUploadResult = await chatRepository.uploadAudio(
                        aiAudioPath,
                        currentState.conversation.userId,
                        currentState.conversation.id,
                      );

                      aiUploadResult.fold(
                        (failure) => null, // Just ignore upload failure, proceed with saving text
                        (aiAudioUrl) {
                          finalAudioUrl = aiAudioUrl;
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
                        isReverseTalkMode: isReverseTalkMode,
                      )),
                      (savedAiMessage) {
                        final updatedMessages = List<Message>.from(newMessages)..add(savedAiMessage);
                        emit(ChatLoaded(
                          conversation: currentState.conversation,
                          messages: updatedMessages,
                          isReverseTalkMode: isReverseTalkMode,
                        ));

                        // Trigger async memory extraction
                        add(ExtractMemoriesAndSummarize(
                          userId: currentState.conversation.userId,
                          conversationId: currentState.conversation.id,
                        ));
                      },
                    );
                  } catch (e) {
                    final cleanMessage = e.toString().replaceAll('Exception: ', '');
                    emit(ChatError(
                      message: cleanMessage,
                      retryEvent: event,
                      conversation: currentState.conversation,
                      messages: newMessages,
                      isReverseTalkMode: isReverseTalkMode,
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

      // Get existing memories to prevent duplicates during extraction
      final memoriesResult = await memoryRepository.getUserMemories(event.userId);
      final existingMemories = memoriesResult.getOrElse(() => []);

      // Extract memories using Gemini
      final newMemories = await memoryService.extractMemories(recentMessages, event.userId, existingMemories);
      
      // Save newly extracted memories to database
      for (final memory in newMemories) {
        await memoryRepository.addMemory(memory);
      }

      // Generate and update conversation summary
      final newSummary = await memoryService.generateConversationSummary(currentState.messages);
      if (newSummary != null && newSummary.isNotEmpty) {
        final summaryResult = await chatRepository.updateConversationSummary(
          conversationId: event.conversationId,
          summary: newSummary,
        );
        summaryResult.fold(
          (failure) {
            if (kDebugMode) {
              print('Failed to save conversation summary: ${failure.message}');
            }
          },
          (_) {
            if (state is ChatLoaded) {
              final freshState = state as ChatLoaded;
              if (freshState.conversation.id == event.conversationId) {
                emit(freshState.copyWith(
                  conversation: freshState.conversation.copyWith(summary: newSummary),
                ));
              }
            }
          },
        );
      }

      // Process structured journal and clear messages in the DB
      await journalService.processConversationInteraction(
        event.userId,
        event.conversationId,
        currentState.messages,
      );
      
      // Track emotional trends: Fetch user emotions and compute conversation's overall state
      final emotionsResult = await chatRepository.getUserEmotions(event.userId);
      await emotionsResult.fold(
        (failure) => null,
        (emotionsList) async {
          if (emotionsList.isNotEmpty) {
            final emotionCounts = <String, int>{};
            for (final record in emotionsList) {
              final emotion = record['emotion'] as String?;
              if (emotion != null) {
                emotionCounts[emotion] = (emotionCounts[emotion] ?? 0) + 1;
              }
            }
            if (emotionCounts.isNotEmpty) {
              var mostFrequentEmotion = 'Neutral';
              var maxCount = 0;
              emotionCounts.forEach((emotion, count) {
                if (count > maxCount) {
                  maxCount = count;
                  mostFrequentEmotion = emotion;
                }
              });

              // Update overall emotional state of conversation in database
              await chatRepository.updateConversationEmotionalState(
                conversationId: event.conversationId,
                overallEmotionalState: mostFrequentEmotion,
              );
            }
          }
        },
      );
    }
  }
}
