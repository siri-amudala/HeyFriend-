import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<ConversationModel> createConversation(String userId);
  Future<ConversationModel> getConversation(String conversationId);
  Future<List<ConversationModel>> getUserConversations(String userId);
  Future<MessageModel> addMessage(MessageModel message);
  Future<List<MessageModel>> getConversationMessages(String conversationId);
  Future<void> addEmotion({required String messageId, required String userId, required String emotion, required String intensity});
  Future<List<Map<String, dynamic>>> getUserEmotions(String userId);
  Future<void> updateConversationEmotionalState({required String conversationId, required String overallEmotionalState});
  Future<void> updateConversationSummary({required String conversationId, required String summary});
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final SupabaseClient supabaseClient;

  ChatRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<ConversationModel> createConversation(String userId) async {
    try {
      final response = await supabaseClient.from('conversations').insert({
        'user_id': userId,
      }).select().single();
      return ConversationModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ConversationModel> getConversation(String conversationId) async {
    try {
      final response = await supabaseClient
          .from('conversations')
          .select()
          .eq('id', conversationId)
          .single();
      return ConversationModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<ConversationModel>> getUserConversations(String userId) async {
    try {
      final response = await supabaseClient
          .from('daily_journals')
          .select()
          .eq('user_id', userId)
          .order('journal_date', ascending: false);

      final List<ConversationModel> list = [];
      for (final e in (response as List)) {
        final String journalId = e['id'] as String;
        final String dateStr = e['journal_date'] as String;
        final date = DateTime.parse(dateStr);

        // Daily Summary
        final dailySummary = e['daily_summary'] as String?;
        if (dailySummary != null && dailySummary.isNotEmpty) {
          final List<String> sectionMoods = [];
          if (e['morning_mood'] != null) sectionMoods.add(e['morning_mood']);
          if (e['afternoon_mood'] != null) sectionMoods.add(e['afternoon_mood']);
          if (e['evening_mood'] != null) sectionMoods.add(e['evening_mood']);
          
          String overallMood = 'Neutral';
          if (sectionMoods.isNotEmpty) {
            final counts = <String, int>{};
            for (final m in sectionMoods) {
              counts[m] = (counts[m] ?? 0) + 1;
            }
            var topMood = sectionMoods.first;
            var maxCount = 0;
            counts.forEach((mood, count) {
              if (count > maxCount) {
                maxCount = count;
                topMood = mood;
              }
            });
            overallMood = topMood;
          }

          list.add(ConversationModel(
            id: '${journalId}_summary',
            userId: userId,
            summary: dailySummary,
            overallEmotionalState: overallMood,
            createdAt: DateTime(date.year, date.month, date.day, 12, 0), // 12:00 PM
          ));
        }

        // Morning
        final morningThought = e['morning_main_thought'] as String?;
        if (morningThought != null && morningThought.isNotEmpty) {
          list.add(ConversationModel(
            id: '${journalId}_morning',
            userId: userId,
            summary: "Main Thought: $morningThought",
            overallEmotionalState: e['morning_mood'] ?? 'Neutral',
            createdAt: DateTime(date.year, date.month, date.day, 9, 0), // 9:00 AM
          ));
        }

        // Afternoon
        final afternoonThought = e['afternoon_main_thought'] as String?;
        if (afternoonThought != null && afternoonThought.isNotEmpty) {
          list.add(ConversationModel(
            id: '${journalId}_afternoon',
            userId: userId,
            summary: "Main Thought: $afternoonThought",
            overallEmotionalState: e['afternoon_mood'] ?? 'Neutral',
            createdAt: DateTime(date.year, date.month, date.day, 14, 0), // 2:00 PM
          ));
        }

        // Evening
        final eveningThought = e['evening_main_thought'] as String?;
        if (eveningThought != null && eveningThought.isNotEmpty) {
          list.add(ConversationModel(
            id: '${journalId}_evening',
            userId: userId,
            summary: "Main Thought: $eveningThought",
            overallEmotionalState: e['evening_mood'] ?? 'Neutral',
            createdAt: DateTime(date.year, date.month, date.day, 20, 0), // 8:00 PM
          ));
        }
      }
      return list;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MessageModel> addMessage(MessageModel message) async {
    try {
      final response = await supabaseClient
          .from('messages')
          .insert(message.toJson())
          .select()
          .single();
      return MessageModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<MessageModel>> getConversationMessages(String conversationId) async {
    try {
      final response = await supabaseClient
          .from('messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);
      return (response as List).map((e) => MessageModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> addEmotion({required String messageId, required String userId, required String emotion, required String intensity}) async {
    try {
      await supabaseClient.from('emotions').insert({
        'message_id': messageId,
        'user_id': userId,
        'emotion': emotion,
        'intensity': intensity,
      });
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getUserEmotions(String userId) async {
    try {
      final response = await supabaseClient
          .from('emotions')
          .select()
          .eq('user_id', userId)
          .order('analysis_date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateConversationEmotionalState({required String conversationId, required String overallEmotionalState}) async {
    try {
      await supabaseClient
          .from('conversations')
          .update({'overall_emotional_state': overallEmotionalState})
          .eq('id', conversationId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateConversationSummary({required String conversationId, required String summary}) async {
    try {
      await supabaseClient
          .from('conversations')
          .update({'summary': summary})
          .eq('id', conversationId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
