import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/forgot_password_usecase.dart';
import '../../features/auth/domain/usecases/get_profile_usecase.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/update_profile_usecase.dart';
import '../../features/auth/domain/usecases/google_sign_in_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/repositories/conversation_repository.dart';
import '../../features/chat/data/repositories/conversation_repository_impl.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/memory/data/datasources/memory_remote_data_source.dart';
import '../../features/memory/data/repositories/memory_repository_impl.dart';
import '../../features/memory/domain/repositories/memory_repository.dart';
import '../../core/services/audio_playback_service.dart';
import '../../core/services/audio_player_manager.dart';
import '../../core/services/audio_recording_service.dart';
import '../../core/services/audio_storage_service.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/prompt_manager.dart';
import '../../core/services/chat_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/services/memory_service.dart';
import '../../core/services/emotion_service.dart';
import '../../features/goals/data/datasources/goals_remote_data_source.dart';
import '../../features/goals/data/repositories/goals_repository_impl.dart';
import '../../features/goals/domain/repositories/goals_repository.dart';
import '../../features/goals/domain/usecases/get_goals_usecase.dart';
import '../../features/goals/domain/usecases/create_goal_usecase.dart';
import '../../features/goals/domain/usecases/update_goal_usecase.dart';
import '../../features/goals/domain/usecases/delete_goal_usecase.dart';
import '../../features/goals/presentation/bloc/goals_bloc.dart';
import '../../features/life_events/data/datasources/life_events_remote_data_source.dart';
import '../../features/life_events/data/repositories/life_events_repository_impl.dart';
import '../../features/life_events/domain/repositories/life_events_repository.dart';
import '../../features/life_events/domain/usecases/get_life_events_usecase.dart';
import '../../features/life_events/domain/usecases/create_life_event_usecase.dart';
import '../../features/life_events/domain/usecases/update_life_event_usecase.dart';
import '../../features/life_events/domain/usecases/delete_life_event_usecase.dart';
import '../../features/life_events/presentation/bloc/life_events_bloc.dart';
import '../../features/reverse_talk/data/datasources/reverse_talk_remote_data_source.dart';
import '../../features/reverse_talk/data/repositories/reverse_talk_repository_impl.dart';
import '../../features/reverse_talk/domain/repositories/reverse_talk_repository.dart';
import '../../features/reverse_talk/domain/usecases/get_reflection_sessions_usecase.dart';
import '../../features/reverse_talk/domain/usecases/save_reflection_session_usecase.dart';
import '../../features/reverse_talk/presentation/bloc/reverse_talk_bloc.dart';
import '../../core/services/reflection_categorizer.dart';
import '../../features/insights/data/repositories/insights_repository_impl.dart';
import '../../features/insights/domain/repositories/insights_repository.dart';
import '../../features/insights/domain/usecases/get_growth_insights_usecase.dart';
import '../../features/insights/presentation/bloc/insights_bloc.dart';
import '../../core/services/insights_generator.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/journal_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Features - Authentication & Profile
  
  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      signupUseCase: sl(),
      forgotPasswordUseCase: sl(),
      logoutUseCase: sl(),
      getProfileUseCase: sl(),
      updateProfileUseCase: sl(),
      googleSignInUseCase: sl(),
    ),
  );
  sl.registerFactory(() => ChatBloc(
        chatRepository: sl(),
        audioRecordingService: sl(),
        audioPlayerManager: sl(),
        chatService: sl(),
        promptManager: sl(),
        getProfileUseCase: sl(),
        ttsService: sl(),
        memoryRepository: sl(),
        memoryService: sl(),
        emotionService: sl(),
        getGoalsUseCase: sl(),
        getLifeEventsUseCase: sl(),
        saveReflectionSessionUseCase: sl(),
        reflectionCategorizer: sl(),
        journalService: sl(),
      ));

  sl.registerFactory(
    () => GoalsBloc(
      getGoalsUseCase: sl(),
      createGoalUseCase: sl(),
      updateGoalUseCase: sl(),
      deleteGoalUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => LifeEventsBloc(
      getLifeEventsUseCase: sl(),
      createLifeEventUseCase: sl(),
      updateLifeEventUseCase: sl(),
      deleteLifeEventUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => ReverseTalkBloc(
      getReflectionSessionsUseCase: sl(),
      saveReflectionSessionUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => InsightsBloc(
      getGrowthInsightsUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GoogleSignInUseCase(sl()));
  sl.registerLazySingleton(() => SignupUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
  
  // Goals Use Cases
  sl.registerLazySingleton(() => GetGoalsUseCase(sl()));
  sl.registerLazySingleton(() => CreateGoalUseCase(sl()));
  sl.registerLazySingleton(() => UpdateGoalUseCase(sl()));
  sl.registerLazySingleton(() => DeleteGoalUseCase(sl()));

  // Life Events Use Cases
  sl.registerLazySingleton(() => GetLifeEventsUseCase(sl()));
  sl.registerLazySingleton(() => CreateLifeEventUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLifeEventUseCase(sl()));
  sl.registerLazySingleton(() => DeleteLifeEventUseCase(sl()));

  // Reverse Talk Use Cases
  sl.registerLazySingleton(() => GetReflectionSessionsUseCase(sl()));
  sl.registerLazySingleton(() => SaveReflectionSessionUseCase(sl()));

  // Insights Use Cases
  sl.registerLazySingleton(() => GetGrowthInsightsUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ConversationRepository>(
    () => ConversationRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(
      remoteDataSource: sl(),
      audioStorageService: sl(),
      speechService: sl(),
    ),
  );
  sl.registerLazySingleton<MemoryRepository>(
    () => MemoryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<GoalsRepository>(
    () => GoalsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LifeEventsRepository>(
    () => LifeEventsRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<ReverseTalkRepository>(
    () => ReverseTalkRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<InsightsRepository>(
    () => InsightsRepositoryImpl(
      chatRemoteDataSource: sl(),
      goalsRemoteDataSource: sl(),
      insightsGenerator: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<MemoryRemoteDataSource>(
    () => MemoryRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<GoalsRemoteDataSource>(
    () => GoalsRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<LifeEventsRemoteDataSource>(
    () => LifeEventsRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<ReverseTalkRemoteDataSource>(
    () => ReverseTalkRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // Core Services
  sl.registerLazySingleton(() => AudioRecordingService());
  sl.registerLazySingleton(() => AudioPlaybackService());
  sl.registerLazySingleton(() => AudioPlayerManager(sl(), sl()));
  sl.registerLazySingleton(() => AudioStorageService(supabaseClient: sl()));
  sl.registerLazySingleton(() => SpeechService(client: sl()));
  sl.registerLazySingleton(() => PromptManager());
  sl.registerLazySingleton(() => ChatService());
  sl.registerLazySingleton(() => TtsService(apiKey: dotenv.env['ELEVEN_LABS_API_KEY'] ?? ''));
  sl.registerLazySingleton(() => MemoryService());
  sl.registerLazySingleton(() => EmotionService(apiKey: dotenv.env['GEMINI_API_KEY'] ?? ''));
  sl.registerLazySingleton(() => ReflectionCategorizer(apiKey: dotenv.env['GEMINI_API_KEY'] ?? ''));
  sl.registerLazySingleton(() => InsightsGenerator(apiKey: dotenv.env['GEMINI_API_KEY'] ?? ''));
  sl.registerLazySingleton(() => NotificationService());
  sl.registerLazySingleton(() => JournalService(supabaseClient: sl()));

  // External services
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  sl.registerLazySingleton(() => http.Client());

  // Eagerly initialize voice/audio services at startup
  sl<AudioRecordingService>();
  sl<AudioPlayerManager>();
  sl<NotificationService>();
}
