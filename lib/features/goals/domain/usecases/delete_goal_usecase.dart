import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/goals_repository.dart';

class DeleteGoalUseCase {
  final GoalsRepository repository;

  DeleteGoalUseCase(this.repository);

  Future<Either<Failure, void>> call(String goalId) {
    return repository.deleteGoal(goalId);
  }
}
