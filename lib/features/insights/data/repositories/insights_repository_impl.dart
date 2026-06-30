import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../chat/data/datasources/chat_remote_data_source.dart';
import '../../../goals/data/datasources/goals_remote_data_source.dart';
import '../../../../core/services/insights_generator.dart';
import '../../domain/entities/growth_insights.dart';
import '../../domain/repositories/insights_repository.dart';

class InsightsRepositoryImpl implements InsightsRepository {
  final ChatRemoteDataSource chatRemoteDataSource;
  final GoalsRemoteDataSource goalsRemoteDataSource;
  final InsightsGenerator insightsGenerator;

  InsightsRepositoryImpl({
    required this.chatRemoteDataSource,
    required this.goalsRemoteDataSource,
    required this.insightsGenerator,
  });

  @override
  Future<Either<Failure, GrowthInsights>> getGrowthInsights(String userId) async {
    try {
      // 1. Fetch conversations
      final conversationsList = await chatRemoteDataSource.getUserConversations(userId);
      final totalConversations = conversationsList.length;

      // 2. Fetch goals
      final goalsList = await goalsRemoteDataSource.getGoals(userId);
      final totalGoals = goalsList.length;
      final completedGoals = goalsList.where((g) => g.status == 'Completed').length;

      // 3. Fetch emotions and build distribution map
      final emotionsRecords = await chatRemoteDataSource.getUserEmotions(userId);
      final emotionDistribution = <String, int>{};
      for (final record in emotionsRecords) {
        final emotion = record['emotion'] as String?;
        if (emotion != null) {
          emotionDistribution[emotion] = (emotionDistribution[emotion] ?? 0) + 1;
        }
      }

      // 4. Generate AI insights
      final generatedMap = await insightsGenerator.generateInsights(
        totalConversations: totalConversations,
        totalGoals: totalGoals,
        completedGoals: completedGoals,
        emotionDistribution: emotionDistribution,
      );

      final insights = GrowthInsights(
        totalConversations: totalConversations,
        totalGoals: totalGoals,
        completedGoals: completedGoals,
        emotionDistribution: emotionDistribution,
        monthlyEmotionalSummary: generatedMap['monthlyEmotionalSummary'] ?? '',
        goalAchievementSummary: generatedMap['goalAchievementSummary'] ?? '',
        stressTriggerAnalysis: generatedMap['stressTriggerAnalysis'] ?? '',
      );

      return Right(insights);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        return Left(ServerFailure('No internet connection. Please check your network.'));
      }
      return Left(ServerFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
