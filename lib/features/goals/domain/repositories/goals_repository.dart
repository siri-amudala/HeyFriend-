import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/goal.dart';

abstract class GoalsRepository {
  Future<Either<Failure, List<Goal>>> getGoals(String userId);
  Future<Either<Failure, Goal>> createGoal(Goal goal);
  Future<Either<Failure, Goal>> updateGoal(Goal goal);
  Future<Either<Failure, void>> deleteGoal(String goalId);
}
