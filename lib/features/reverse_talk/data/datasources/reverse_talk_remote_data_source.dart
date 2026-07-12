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
          .from('daily_journals')
          .select()
          .eq('user_id', userId)
          .order('journal_date', ascending: false);

      final List<ReflectionSessionModel> list = [];
      for (final e in (response as List)) {
        final String journalId = e['id'] as String;
        final String dateStr = e['journal_date'] as String;
        final date = DateTime.parse(dateStr);
        final aiReflection = e['ai_reflection'] as String?;

        if (aiReflection != null && aiReflection.isNotEmpty) {
          list.add(ReflectionSessionModel(
            id: '${journalId}_reflection',
            userId: userId,
            questionText: 'AI Reflection',
            topicCategory: 'Growth',
            userResponse: aiReflection,
            createdAt: DateTime(date.year, date.month, date.day, 23, 59), // 11:59 PM
          ));
        }
      }
      return list;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ReflectionSessionModel> saveReflectionSession(ReflectionSessionModel session) async {
    // Return back the session directly to support UI state transitions, since the database
    // logic is now handled in structured Daily Journal processing.
    return session;
  }
}
