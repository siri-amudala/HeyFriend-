import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/life_event.dart';
import '../repositories/life_events_repository.dart';

class UpdateLifeEventUseCase {
  final LifeEventsRepository repository;

  UpdateLifeEventUseCase(this.repository);

  Future<Either<Failure, LifeEvent>> call(LifeEvent event) {
    return repository.updateLifeEvent(event);
  }
}
