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
          .from('conversations')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => ConversationModel.fromJson(e)).toList();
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
}
