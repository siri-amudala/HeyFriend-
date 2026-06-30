import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/goal_model.dart';

abstract class GoalsRemoteDataSource {
  Future<List<GoalModel>> getGoals(String userId);
  Future<GoalModel> createGoal(GoalModel goal);
  Future<GoalModel> updateGoal(GoalModel goal);
  Future<void> deleteGoal(String goalId);
}

class GoalsRemoteDataSourceImpl implements GoalsRemoteDataSource {
  final SupabaseClient supabaseClient;

  GoalsRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<GoalModel>> getGoals(String userId) async {
    try {
      final response = await supabaseClient
          .from('goals')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => GoalModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<GoalModel> createGoal(GoalModel goal) async {
    try {
      // Remove id from json so Supabase auto-generates uuid
      final data = goal.toJson();
      data.remove('id');
      
      final response = await supabaseClient
          .from('goals')
          .insert(data)
          .select()
          .single();
      return GoalModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<GoalModel> updateGoal(GoalModel goal) async {
    try {
      final response = await supabaseClient
          .from('goals')
          .update(goal.toJson())
          .eq('id', goal.id)
          .select()
          .single();
      return GoalModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    try {
      await supabaseClient.from('goals').delete().eq('id', goalId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
