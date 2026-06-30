import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/reflection_session.dart';
import '../../domain/repositories/reverse_talk_repository.dart';
import '../datasources/reverse_talk_remote_data_source.dart';
import '../models/reflection_session_model.dart';

class ReverseTalkRepositoryImpl implements ReverseTalkRepository {
  final ReverseTalkRemoteDataSource remoteDataSource;

  ReverseTalkRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ReflectionSession>>> getReflectionSessions(String userId) async {
    try {
      final result = await remoteDataSource.getReflectionSessions(userId);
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
  Future<Either<Failure, ReflectionSession>> saveReflectionSession(ReflectionSession session) async {
    try {
      final model = ReflectionSessionModel.fromEntity(session);
      final result = await remoteDataSource.saveReflectionSession(model);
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
}
