import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/reflection_session.dart';
import '../repositories/reverse_talk_repository.dart';

class SaveReflectionSessionUseCase {
  final ReverseTalkRepository repository;

  SaveReflectionSessionUseCase(this.repository);

  Future<Either<Failure, ReflectionSession>> call(ReflectionSession session) {
    return repository.saveReflectionSession(session);
  }
}
