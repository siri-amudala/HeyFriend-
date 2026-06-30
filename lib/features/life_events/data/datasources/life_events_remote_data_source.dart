import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/life_event_model.dart';

abstract class LifeEventsRemoteDataSource {
  Future<List<LifeEventModel>> getLifeEvents(String userId);
  Future<LifeEventModel> createLifeEvent(LifeEventModel event);
  Future<LifeEventModel> updateLifeEvent(LifeEventModel event);
  Future<void> deleteLifeEvent(String eventId);
}

class LifeEventsRemoteDataSourceImpl implements LifeEventsRemoteDataSource {
  final SupabaseClient supabaseClient;

  LifeEventsRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<List<LifeEventModel>> getLifeEvents(String userId) async {
    try {
      final response = await supabaseClient
          .from('life_events')
          .select()
          .eq('user_id', userId)
          .order('event_date', ascending: true); // Chronological order
      return (response as List).map((e) => LifeEventModel.fromJson(e)).toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LifeEventModel> createLifeEvent(LifeEventModel event) async {
    try {
      final data = event.toJson();
      data.remove('id'); // Supabase generates UUID
      
      final response = await supabaseClient
          .from('life_events')
          .insert(data)
          .select()
          .single();
      return LifeEventModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<LifeEventModel> updateLifeEvent(LifeEventModel event) async {
    try {
      final response = await supabaseClient
          .from('life_events')
          .update(event.toJson())
          .eq('id', event.id)
          .select()
          .single();
      return LifeEventModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteLifeEvent(String eventId) async {
    try {
      await supabaseClient.from('life_events').delete().eq('id', eventId);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}
