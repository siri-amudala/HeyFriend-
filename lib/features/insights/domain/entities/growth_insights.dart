import 'package:equatable/equatable.dart';

class GrowthInsights extends Equatable {
  final int totalConversations;
  final int totalGoals;
  final int completedGoals;
  final Map<String, int> emotionDistribution;
  final String monthlyEmotionalSummary;
  final String goalAchievementSummary;
  final String stressTriggerAnalysis;

  const GrowthInsights({
    required this.totalConversations,
    required this.totalGoals,
    required this.completedGoals,
    required this.emotionDistribution,
    required this.monthlyEmotionalSummary,
    required this.goalAchievementSummary,
    required this.stressTriggerAnalysis,
  });

  @override
  List<Object?> get props => [
        totalConversations,
        totalGoals,
        completedGoals,
        emotionDistribution,
        monthlyEmotionalSummary,
        goalAchievementSummary,
        stressTriggerAnalysis,
      ];
}
