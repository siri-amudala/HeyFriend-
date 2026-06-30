import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/life_event.dart';

abstract class LifeEventsRepository {
  Future<Either<Failure, List<LifeEvent>>> getLifeEvents(String userId);
  Future<Either<Failure, LifeEvent>> createLifeEvent(LifeEvent event);
  Future<Either<Failure, LifeEvent>> updateLifeEvent(LifeEvent event);
  Future<Either<Failure, void>> deleteLifeEvent(String eventId);
}
