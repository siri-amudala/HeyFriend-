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
      // 1. Fetch manual life events
      final response = await supabaseClient
          .from('life_events')
          .select()
          .eq('user_id', userId)
          .order('event_date', ascending: true);
      final List<LifeEventModel> events = (response as List)
          .map((e) => LifeEventModel.fromJson(e))
          .toList();

      // 2. Fetch daily journal entries
      final journalResponse = await supabaseClient
          .from('daily_journals')
          .select()
          .eq('user_id', userId)
          .order('journal_date', ascending: true);

      // 3. Synthesize life events from daily journals
      for (final e in (journalResponse as List)) {
        final String journalId = e['id'] as String;
        final String dateStr = e['journal_date'] as String;
        final date = DateTime.parse(dateStr);

        // Morning Event
        final morningEvent = e['morning_key_event'] as String?;
        if (morningEvent != null && morningEvent.isNotEmpty) {
          events.add(LifeEventModel(
            id: '${journalId}_morning_event',
            userId: userId,
            title: morningEvent,
            description: '',
            category: 'Other',
            eventDate: DateTime(date.year, date.month, date.day, 9, 0), // 9:00 AM
            emotionalImpact: 'Neutral',
            createdAt: date,
            updatedAt: date,
          ));
        }

        // Afternoon Event
        final afternoonEvent = e['afternoon_key_event'] as String?;
        if (afternoonEvent != null && afternoonEvent.isNotEmpty) {
          events.add(LifeEventModel(
            id: '${journalId}_afternoon_event',
            userId: userId,
            title: afternoonEvent,
            description: '',
            category: 'Other',
            eventDate: DateTime(date.year, date.month, date.day, 14, 0), // 2:00 PM
            emotionalImpact: 'Neutral',
            createdAt: date,
            updatedAt: date,
          ));
        }

        // Evening Event
        final eveningEvent = e['evening_key_event'] as String?;
        if (eveningEvent != null && eveningEvent.isNotEmpty) {
          events.add(LifeEventModel(
            id: '${journalId}_evening_event',
            userId: userId,
            title: eveningEvent,
            description: '',
            category: 'Other',
            eventDate: DateTime(date.year, date.month, date.day, 20, 0), // 8:00 PM
            emotionalImpact: 'Neutral',
            createdAt: date,
            updatedAt: date,
          ));
        }
      }

      // Sort chronologically
      events.sort((a, b) => a.eventDate.compareTo(b.eventDate));
      return events;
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
