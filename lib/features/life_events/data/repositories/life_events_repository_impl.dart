import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/life_event.dart';
import '../../domain/repositories/life_events_repository.dart';
import '../datasources/life_events_remote_data_source.dart';
import '../models/life_event_model.dart';

class LifeEventsRepositoryImpl implements LifeEventsRepository {
  final LifeEventsRemoteDataSource remoteDataSource;

  LifeEventsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<LifeEvent>>> getLifeEvents(String userId) async {
    try {
      final result = await remoteDataSource.getLifeEvents(userId);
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
  Future<Either<Failure, LifeEvent>> createLifeEvent(LifeEvent event) async {
    try {
      final model = LifeEventModel.fromEntity(event);
      final result = await remoteDataSource.createLifeEvent(model);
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
  Future<Either<Failure, LifeEvent>> updateLifeEvent(LifeEvent event) async {
    try {
      final model = LifeEventModel.fromEntity(event);
      final result = await remoteDataSource.updateLifeEvent(model);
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
  Future<Either<Failure, void>> deleteLifeEvent(String eventId) async {
    try {
      await remoteDataSource.deleteLifeEvent(eventId);
      return const Right(null);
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
