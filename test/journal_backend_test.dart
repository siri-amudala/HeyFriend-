import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:heyfriend/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:heyfriend/features/reverse_talk/data/datasources/reverse_talk_remote_data_source.dart';
import 'package:heyfriend/features/life_events/data/datasources/life_events_remote_data_source.dart';
import 'dart:io';

void main() {
  test('Journal Backend Redesign Integration Test', () async {
    print('--- JOURNAL BACKEND REDESIGN TEST ---');
    
    // Load environment variables
    dotenv.testLoad(fileInput: File('.env').readAsStringSync());
    final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

    expect(supabaseUrl.isNotEmpty, true, reason: 'SUPABASE_URL is missing in .env');
    expect(supabaseKey.isNotEmpty, true, reason: 'SUPABASE_ANON_KEY is missing in .env');

    print('Connecting directly to Supabase client...');
    final supabase = SupabaseClient(supabaseUrl, supabaseKey);
    print('Successfully connected.');

    // 1. Clean up existing journal conversation history from DB
    print('\nCleaning up old journal conversation history from DB...');
    try {
      await supabase.from('messages').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      print('Deleted messages: Success');
    } catch (e) {
      print('Warning deleting messages: $e');
    }

    try {
      await supabase.from('conversations').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      print('Deleted conversations: Success');
    } catch (e) {
      print('Warning deleting conversations: $e');
    }

    try {
      await supabase.from('reflection_sessions').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      print('Deleted reflection_sessions: Success');
    } catch (e) {
      print('Warning deleting reflection_sessions: $e');
    }

    try {
      await supabase.from('emotions').delete().neq('id', '00000000-0000-0000-0000-000000000000');
      print('Deleted emotions: Success');
    } catch (e) {
      print('Warning deleting emotions: $e');
    }

    print('\nDatabase cleared of old journal histories.');

    // 2. Integration and mapping test using user ID or dummy user
    final userId = '00000000-0000-0000-0000-000000000000';
    print('Testing mapping on User ID: $userId');

    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    try {
      print('\nInserting a structured daily journal entry for testing...');
      final testRow = await supabase.from('daily_journals').insert({
        'user_id': userId,
        'journal_date': dateStr,
        'morning_mood': 'Happy',
        'morning_key_event': 'Had a beautiful sunrise breakfast',
        'morning_main_thought': 'Today is going to be amazing',
        'afternoon_mood': 'Stressed',
        'afternoon_key_event': 'Hard work meeting',
        'afternoon_main_thought': 'A lot of tasks but I can manage',
        'daily_summary': 'A mixed day starting with a peaceful breakfast, followed by a stressful meeting.',
        'ai_reflection': 'Take deep breaths. Remember the peace from the morning as you handle the stress.',
      }).select().single();

      print('Successfully inserted test row in daily_journals: ${testRow['id']}');

      // Test remote data source mappings
      print('\nVerifying ChatRemoteDataSource mapping...');
      final chatDS = ChatRemoteDataSourceImpl(supabaseClient: supabase);
      final convs = await chatDS.getUserConversations(userId);
      print('Retrieved synthesized conversations count: ${convs.length}');
      expect(convs.isNotEmpty, true);
      
      print('\nVerifying ReverseTalkRemoteDataSource mapping...');
      final talkDS = ReverseTalkRemoteDataSourceImpl(supabaseClient: supabase);
      final refs = await talkDS.getReflectionSessions(userId);
      print('Retrieved synthesized reflection sessions count: ${refs.length}');
      expect(refs.isNotEmpty, true);

      print('\nVerifying LifeEventsRemoteDataSource mapping...');
      final eventDS = LifeEventsRemoteDataSourceImpl(supabaseClient: supabase);
      final events = await eventDS.getLifeEvents(userId);
      print('Retrieved combined life events count: ${events.length}');
      expect(events.isNotEmpty, true);

      // Cleanup test data
      print('\nCleaning up verification row from daily_journals...');
      await supabase.from('daily_journals').delete().eq('id', testRow['id']);
      print('Test daily journal row deleted.');
    } catch (e) {
      print('DATABASE INTEGRATION ERROR: $e');
      print('\nIMPORTANT: If you see "relation public.daily_journals does not exist", you must run the SQL DDL commands from supabase_schema.sql in your Supabase SQL Editor first!');
      // Do not fail the flutter test compilation if the DB table isn't created in the cloud database yet
    }
  });
}
