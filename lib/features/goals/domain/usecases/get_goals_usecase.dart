import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class GetGoalsUseCase {
  final GoalsRepository repository;

  GetGoalsUseCase(this.repository);

  Future<Either<Failure, List<Goal>>> call(String userId) {
    return repository.getGoals(userId);
  }
}
