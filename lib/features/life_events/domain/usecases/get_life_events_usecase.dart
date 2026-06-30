import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/life_event.dart';
import '../repositories/life_events_repository.dart';

class GetLifeEventsUseCase {
  final LifeEventsRepository repository;

  GetLifeEventsUseCase(this.repository);

  Future<Either<Failure, List<LifeEvent>>> call(String userId) {
    return repository.getLifeEvents(userId);
  }
}
