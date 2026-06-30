import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/reflection_session.dart';
import '../repositories/reverse_talk_repository.dart';

class GetReflectionSessionsUseCase {
  final ReverseTalkRepository repository;

  GetReflectionSessionsUseCase(this.repository);

  Future<Either<Failure, List<ReflectionSession>>> call(String userId) {
    return repository.getReflectionSessions(userId);
  }
}
