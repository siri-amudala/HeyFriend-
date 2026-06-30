import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/life_event.dart';
import '../repositories/life_events_repository.dart';

class CreateLifeEventUseCase {
  final LifeEventsRepository repository;

  CreateLifeEventUseCase(this.repository);

  Future<Either<Failure, LifeEvent>> call(LifeEvent event) {
    return repository.createLifeEvent(event);
  }
}
