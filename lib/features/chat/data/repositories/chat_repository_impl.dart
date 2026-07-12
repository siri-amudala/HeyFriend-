import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/audio_storage_service.dart';
import '../../../../core/services/speech_service.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final AudioStorageService audioStorageService;
  final SpeechService speechService;

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.audioStorageService,
    required this.speechService,
  });

  @override
  Future<Either<Failure, Conversation>> createConversation(String userId) async {
    try {
      final result = await remoteDataSource.createConversation(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Conversation>> getConversation(String conversationId) async {
    try {
      final result = await remoteDataSource.getConversation(conversationId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Conversation>>> getUserConversations(String userId) async {
    try {
      final result = await remoteDataSource.getUserConversations(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Message>> addMessage(Message message) async {
    try {
      final model = MessageModel.fromEntity(message);
      final result = await remoteDataSource.addMessage(model);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Message>>> getConversationMessages(String conversationId) async {
    try {
      final result = await remoteDataSource.getConversationMessages(conversationId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadAudio(String filePath, String userId, String conversationId) async {
    try {
      final url = await audioStorageService.uploadAudio(filePath, userId, conversationId);
      return Right(url);
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Failed to upload audio: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> transcribeAudio(String filePath) async {
    try {
      final text = await speechService.transcribeAudio(filePath);
      return Right(text);
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      final errMsg = e.toString().replaceAll('Exception: ', '');
      return Left(ServerFailure(errMsg));
    }
  }

  @override
  Future<Either<Failure, void>> addEmotion({required String messageId, required String userId, required String emotion, required String intensity}) async {
    try {
      await remoteDataSource.addEmotion(messageId: messageId, userId: userId, emotion: emotion, intensity: intensity);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getUserEmotions(String userId) async {
    try {
      final result = await remoteDataSource.getUserEmotions(userId);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateConversationEmotionalState({required String conversationId, required String overallEmotionalState}) async {
    try {
      await remoteDataSource.updateConversationEmotionalState(conversationId: conversationId, overallEmotionalState: overallEmotionalState);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateConversationSummary({required String conversationId, required String summary}) async {
    try {
      await remoteDataSource.updateConversationSummary(conversationId: conversationId, summary: summary);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure(e.toString()));
    }
  }
}
