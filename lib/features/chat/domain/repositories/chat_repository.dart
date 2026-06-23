import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import 'conversation_repository.dart';

abstract class ChatRepository extends ConversationRepository {
  Future<Either<Failure, String>> uploadAudio(String filePath, String userId, String conversationId);
  Future<Either<Failure, String>> transcribeAudio(String filePath);
}
