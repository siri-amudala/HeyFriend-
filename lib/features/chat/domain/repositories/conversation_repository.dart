import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/conversation.dart';
import '../entities/message.dart';

abstract class ConversationRepository {
  Future<Either<Failure, Conversation>> createConversation(String userId);
  Future<Either<Failure, Conversation>> getConversation(String conversationId);
  Future<Either<Failure, List<Conversation>>> getUserConversations(String userId);
  Future<Either<Failure, Message>> addMessage(Message message);
  Future<Either<Failure, List<Message>>> getConversationMessages(String conversationId);
  Future<Either<Failure, void>> addEmotion({required String messageId, required String userId, required String emotion, required String intensity});
  Future<Either<Failure, List<Map<String, dynamic>>>> getUserEmotions(String userId);
  Future<Either<Failure, void>> updateConversationEmotionalState({required String conversationId, required String overallEmotionalState});
  Future<Either<Failure, void>> updateConversationSummary({required String conversationId, required String summary});
}
