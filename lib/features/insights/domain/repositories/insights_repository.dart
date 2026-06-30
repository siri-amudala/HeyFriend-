import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/growth_insights.dart';

abstract class InsightsRepository {
  Future<Either<Failure, GrowthInsights>> getGrowthInsights(String userId);
}
