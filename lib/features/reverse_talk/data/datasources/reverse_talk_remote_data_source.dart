import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/reflection_session_model.dart';

abstract class ReverseTalkRemoteDataSource {
  Future<List<ReflectionSessionModel>> getReflectionSessions(String userId);
  Future<ReflectionSessionModel> saveReflectionSession(ReflectionSessionModel session);
}

class ReverseTalkRemoteDataSourceImpl implements ReverseTalkRemoteDataSource {
  final SupabaseClient supabaseClient;

  ReverseTalkRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<ReflectionSessionModel>> getReflectionSessions(String userId) async {
    try {
      final response = await supabaseClient
          .from('reflection_sessions')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => ReflectionSessionModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ReflectionSessionModel> saveReflectionSession(ReflectionSessionModel session) async {
    try {
      final data = session.toJson();
      data.remove('id'); // let Supabase generate UUID
      
      final response = await supabaseClient
          .from('reflection_sessions')
          .insert(data)
          .select()
          .single();
      return ReflectionSessionModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
