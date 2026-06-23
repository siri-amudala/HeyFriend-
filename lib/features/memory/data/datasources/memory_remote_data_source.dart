import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/memory_model.dart';

abstract class MemoryRemoteDataSource {
  Future<List<MemoryModel>> getUserMemories(String userId);
  Future<MemoryModel> addMemory(MemoryModel memory);
  Future<void> deleteMemory(String memoryId);
}

class MemoryRemoteDataSourceImpl implements MemoryRemoteDataSource {
  final SupabaseClient supabaseClient;

  MemoryRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<MemoryModel>> getUserMemories(String userId) async {
    try {
      final response = await supabaseClient
          .from('memories')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => MemoryModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<MemoryModel> addMemory(MemoryModel memory) async {
    try {
      final response = await supabaseClient
          .from('memories')
          .insert(memory.toJson())
          .select()
          .single();
      return MemoryModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteMemory(String memoryId) async {
    try {
      await supabaseClient.from('memories').delete().eq('id', memoryId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
