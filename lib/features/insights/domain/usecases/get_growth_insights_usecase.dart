import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/growth_insights.dart';
import '../repositories/insights_repository.dart';

class GetGrowthInsightsUseCase {
  final InsightsRepository repository;

  GetGrowthInsightsUseCase(this.repository);

  Future<Either<Failure, GrowthInsights>> call(String userId) {
    return repository.getGrowthInsights(userId);
  }
}
