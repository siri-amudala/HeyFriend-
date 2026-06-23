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
}
