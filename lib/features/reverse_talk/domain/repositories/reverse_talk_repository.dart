import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/reflection_session.dart';

abstract class ReverseTalkRepository {
  Future<Either<Failure, List<ReflectionSession>>> getReflectionSessions(String userId);
  Future<Either<Failure, ReflectionSession>> saveReflectionSession(ReflectionSession session);
}
