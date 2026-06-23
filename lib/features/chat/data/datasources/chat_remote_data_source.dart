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
}
