import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import '../../features/chat/domain/entities/message.dart';
import '../utils/api_error_handler.dart';

class JournalService {
  final SupabaseClient supabaseClient;
  final String _apiKey;

  JournalService({required this.supabaseClient, String? apiKey})
      : _apiKey = (apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '').trim();

  /// Processes a chat session at the end of a message turn to extract structured journal data,
  /// upsert it, update summaries and reflections, and clear detailed message history from the database.
  Future<void> processConversationInteraction(
    String userId,
    String conversationId,
    List<Message> messages,
  ) async {
    if (messages.isEmpty) return;

    final conversationText = messages.map((m) {
      final sender = m.sender == SenderType.user ? "User" : "AI";
      return "$sender: ${m.text}";
    }).join('\n');

    final timeOfDay = _determineTimeOfDay(DateTime.now());
    await _updateSectionData(userId, timeOfDay, conversationText);

    // Clean up detailed messages for this conversation to reduce storage
    try {
      await supabaseClient.from('messages').delete().eq('conversation_id', conversationId);
      if (kDebugMode) {
        debugPrint('Successfully cleared messages for conversation: $conversationId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to clear messages for conversation: $e');
      }
    }
  }

  /// Processes a single reflection session Q&A, extracts journal data, updates the database,
  /// and updates the daily summary and reflection.
  Future<void> processReflectionInteraction(
    String userId,
    String question,
    String response,
  ) async {
    if (question.isEmpty || response.isEmpty) return;

    final interactionText = "AI: $question\nUser: $response";
    final timeOfDay = _determineTimeOfDay(DateTime.now());
    await _updateSectionData(userId, timeOfDay, interactionText);

    // Ensure we delete from the legacy reflection_sessions table if anything got written
    try {
      await supabaseClient.from('reflection_sessions').delete().eq('user_id', userId).eq('user_response', response);
    } catch (_) {}
  }

  /// Fetches today's journal summary for a user if it exists.
  Future<String?> getTodayJournalSummary(String userId) async {
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    try {
      final rows = await supabaseClient
          .from('daily_journals')
          .select('daily_summary')
          .eq('user_id', userId)
          .eq('journal_date', dateStr);
      if (rows.isNotEmpty) {
        return rows.first['daily_summary'] as String?;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to fetch today\'s journal summary: $e');
      }
    }
    return null;
  }

  /// Determines the section key based on time of day.
  String _determineTimeOfDay(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) {
      return 'morning';
    } else if (hour >= 12 && hour < 17) {
      return 'afternoon';
    } else {
      return 'evening';
    }
  }

  /// Extract and upsert section data.
  Future<void> _updateSectionData(
    String userId,
    String section, // 'morning', 'afternoon', or 'evening'
    String newContent,
  ) async {
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    try {
      // 1. Fetch today's journal entry or create it if not exists
      Map<String, dynamic>? journalRow;
      final existingRows = await supabaseClient
          .from('daily_journals')
          .select()
          .eq('user_id', userId)
          .eq('journal_date', dateStr);

      if (existingRows.isNotEmpty) {
        journalRow = existingRows.first;
      } else {
        journalRow = await supabaseClient
            .from('daily_journals')
            .insert({
              'user_id': userId,
              'journal_date': dateStr,
            })
            .select()
            .single();
      }



      // Get existing section values
      final existingMood = journalRow['${section}_mood'] as String?;
      final existingKeyEvent = journalRow['${section}_key_event'] as String?;
      final existingMainThought = journalRow['${section}_main_thought'] as String?;

      // 2. Call LLM to extract or combine
      Map<String, dynamic> extracted;
      if (existingMainThought != null && existingMainThought.isNotEmpty) {
        extracted = await _combineWithExisting(
          section: section,
          existingMood: existingMood ?? 'Neutral',
          existingKeyEvent: existingKeyEvent ?? '',
          existingMainThought: existingMainThought,
          newContent: newContent,
        );
      } else {
        extracted = await _extractFromScratch(newContent);
      }

      // 3. Update section values in database
      final updatedRow = await supabaseClient
          .from('daily_journals')
          .update({
            '${section}_mood': extracted['mood'] ?? 'Neutral',
            '${section}_key_event': extracted['key_event'] ?? '',
            '${section}_main_thought': extracted['main_thought'] ?? '',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', journalRow['id'])
          .select()
          .single();

      // 4. Generate daily summary and AI reflection based on updated sections
      await _generateAndSaveDailySummaryAndReflection(updatedRow);

    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error in _updateSectionData: $e');
      }
    }
  }

  /// Helper to extract Mood, Key Event, and Main Thought from scratch.
  Future<Map<String, dynamic>> _extractFromScratch(String content) async {
    final prompt = '''
Analyze the following conversation text and extract the user's structured journal data for this interaction.
You need to return a JSON object with the following keys:
- "mood": The overall mood of the user during this interaction. Must be exactly one of: "Happy", "Sad", "Angry", "Stressed", "Anxious", "Neutral".
- "key_event": A very brief, concise phrase describing the main event or topic discussed (e.g., "Studied for exam", "Felt sick", "Had lunch with mom"). Max 6 words.
- "main_thought": A single concise sentence expressing the user's main thought, feeling, or reflection (e.g., "Worried about the grade but hopeful", "Really glad to catch up"). Max 15 words.

Conversation:
$content

Return ONLY valid JSON.
''';

    final resultText = await _callLLM(prompt);
    return _parseJsonOutput(resultText);
  }

  /// Helper to combine new content with existing section data.
  Future<Map<String, dynamic>> _combineWithExisting({
    required String section,
    required String existingMood,
    required String existingKeyEvent,
    required String existingMainThought,
    required String newContent,
  }) async {
    final prompt = '''
We are updating a user's structured daily journal.
For the ${section} section, we already have these existing entries:
- Existing Mood: "$existingMood"
- Existing Key Event: "$existingKeyEvent"
- Existing Main Thought: "$existingMainThought"

The user just had another conversation during this same time period:
$newContent

Combine the existing entries and the new interaction into a single set of updated values for this section.
Choose the most appropriate overall Mood (must be exactly one of: "Happy", "Sad", "Angry", "Stressed", "Anxious", "Neutral").
Synthesize a single Key Event representing both the old and new events (Max 8 words).
Synthesize a single Main Thought capturing the user's primary reflection/state across both interactions (Max 15 words).

Return a JSON object with keys "mood", "key_event", and "main_thought".
Return ONLY valid JSON.
''';

    final resultText = await _callLLM(prompt);
    return _parseJsonOutput(resultText);
  }

  /// Generates the Daily Summary and AI Reflection based on all populated sections.
  Future<void> _generateAndSaveDailySummaryAndReflection(Map<String, dynamic> row) async {
    final List<String> sectionsText = [];

    if (row['morning_main_thought'] != null && (row['morning_main_thought'] as String).isNotEmpty) {
      sectionsText.add(
          'Morning:\n- Mood: ${row['morning_mood']}\n- Key Event: ${row['morning_key_event']}\n- Main Thought: ${row['morning_main_thought']}');
    }
    if (row['afternoon_main_thought'] != null && (row['afternoon_main_thought'] as String).isNotEmpty) {
      sectionsText.add(
          'Afternoon:\n- Mood: ${row['afternoon_mood']}\n- Key Event: ${row['afternoon_key_event']}\n- Main Thought: ${row['afternoon_main_thought']}');
    }
    if (row['evening_main_thought'] != null && (row['evening_main_thought'] as String).isNotEmpty) {
      sectionsText.add(
          'Evening:\n- Mood: ${row['evening_mood']}\n- Key Event: ${row['evening_key_event']}\n- Main Thought: ${row['evening_main_thought']}');
    }

    if (sectionsText.isEmpty) return;

    final prompt = '''
You are an AI that writes daily journal summaries and reflections.
Based on the following structured daily journal sections for a user's day:

${sectionsText.join('\n\n')}

Write:
1. A cohesive, supportive Daily Summary of their day in 1-2 sentences. Do not use placeholders. Keep it natural. Max 35 words.
2. A thoughtful, encouraging, and empathetic AI Reflection (2-3 sentences) offering insights or guidance based on their day's mood and experiences. Max 50 words.

Return a JSON object with the following keys:
- "daily_summary": "..."
- "ai_reflection": "..."

Return ONLY valid JSON.
''';

    try {
      final resultText = await _callLLM(prompt);
      final parsed = _parseJsonOutput(resultText);

      await supabaseClient
          .from('daily_journals')
          .update({
            'daily_summary': parsed['daily_summary'] ?? '',
            'ai_reflection': parsed['ai_reflection'] ?? '',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', row['id']);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error generating daily summary/reflection: $e');
      }
    }
  }

  /// General LLM caller (Gemini with Groq fallback).
  Future<String> _callLLM(String prompt) async {
    final groqKey = (dotenv.env['GROQ_API_KEY'] ?? '').trim();

    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      return _callGroq(prompt, groqKey);
    }

    if (_apiKey.isEmpty) {
      throw Exception('Gemini API key missing');
    }

    try {
      return await runWithRetry(
        action: () async {
          final model = GenerativeModel(
            model: 'gemini-2.5-flash',
            apiKey: _apiKey,
            generationConfig: GenerationConfig(
              temperature: 0.2,
            ),
          );

          final response = await model.generateContent([Content.text(prompt)]);
          return response.text ?? '{}';
        },
        shouldRetry: (err) {
          if (isGeminiQuotaExceeded(err)) return false;
          final errStr = err.toString().toLowerCase();
          return errStr.contains('socketexception') ||
              errStr.contains('timeout') ||
              errStr.contains('500') ||
              errStr.contains('503');
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini call failed: $e. Attempting Groq fallback...');
      }
      if (groqKey.isNotEmpty) {
        return _callGroq(prompt, groqKey);
      }
      rethrow;
    }
  }

  /// Calls Groq Llama API as fallback.
  Future<String> _callGroq(String prompt, String apiKey) async {
    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final body = jsonEncode({
      'model': 'llama-3.1-8b-instant',
      'messages': [
        {'role': 'user', 'content': prompt}
      ],
      'temperature': 0.2,
    });

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: body,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else {
      throw Exception('Groq API Error: ${response.statusCode}');
    }
  }

  /// Simple JSON parser that cleans up markdown tags if present.
  Map<String, dynamic> _parseJsonOutput(String text) {
    var clean = text.trim();
    if (clean.startsWith('```json')) {
      clean = clean.substring(7);
    }
    if (clean.endsWith('```')) {
      clean = clean.substring(0, clean.length - 3);
    }
    clean = clean.trim();

    try {
      return jsonDecode(clean) as Map<String, dynamic>;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to parse LLM response as JSON: $text');
      }
      return {};
    }
  }
}
