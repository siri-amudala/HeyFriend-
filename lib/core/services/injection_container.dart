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
      ));

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => GoogleSignInUseCase(sl()));
  sl.registerLazySingleton(() => SignupUseCase(sl()));
  sl.registerLazySingleton(() => ForgotPasswordUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));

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

  // Core Services
  sl.registerLazySingleton(() => AudioRecordingService());
  sl.registerLazySingleton(() => AudioPlaybackService());
  sl.registerLazySingleton(() => AudioPlayerManager(sl()));
  sl.registerLazySingleton(() => AudioStorageService(supabaseClient: sl()));
  sl.registerLazySingleton(() => SpeechService(client: sl()));
  sl.registerLazySingleton(() => PromptManager());
  sl.registerLazySingleton(() => ChatService());
  sl.registerLazySingleton(() => TtsService(apiKey: dotenv.env['ELEVEN_LABS_API_KEY'] ?? ''));
  sl.registerLazySingleton(() => MemoryService());

  // External services
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  sl.registerLazySingleton(() => http.Client());

  // Eagerly initialize voice/audio services at startup
  sl<AudioRecordingService>();
  sl<AudioPlayerManager>();
}
