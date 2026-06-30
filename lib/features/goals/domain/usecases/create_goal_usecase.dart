import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class CreateGoalUseCase {
  final GoalsRepository repository;

  CreateGoalUseCase(this.repository);

  Future<Either<Failure, Goal>> call(Goal goal) {
    return repository.createGoal(goal);
  }
}
