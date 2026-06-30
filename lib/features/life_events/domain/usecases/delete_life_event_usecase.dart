import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/life_events_repository.dart';

class DeleteLifeEventUseCase {
  final LifeEventsRepository repository;

  DeleteLifeEventUseCase(this.repository);

  Future<Either<Failure, void>> call(String eventId) {
    return repository.deleteLifeEvent(eventId);
  }
}
