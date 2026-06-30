import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/api_error_handler.dart';

class ReflectionCategorizer {
  final String _apiKey;

  ReflectionCategorizer({String? apiKey}) : _apiKey = (apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '').trim();

  Future<String> categorize(String question, String responseText) async {
    if (question.isEmpty || responseText.isEmpty) {
      return 'Other';
    }

    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';
    final prompt = '''
You are an AI that classifies therapeutic and self-reflection interactions.
Analyze the following reflection question asked by the AI, and the user's emotional response.
Classify the interaction into exactly one of these categories:
- Academic
- Career
- Health
- Personal Growth
- Relationship
- Emotional Well-being
- Other

AI Question: "$question"
User Response: "$responseText"

Return ONLY the single category name (exactly as spelled above, e.g., "Personal Growth" or "Relationship"). Do not include any explanations, introduction, or punctuation.
''';

    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      return _categorizeWithGroq(prompt, groqKey);
    }

    if (_apiKey.isEmpty) {
      return 'Other';
    }

    try {
      final category = await runWithRetry(
        action: () async {
          final model = GenerativeModel(
            model: 'gemini-2.5-flash',
            apiKey: _apiKey,
            generationConfig: GenerationConfig(
              temperature: 0.1,
            ),
          );

          final response = await model.generateContent([Content.text(prompt)]);
          final text = response.text?.trim() ?? 'Other';
          return text;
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

      return _normalizeCategory(category);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini reflection categorization failed: $e. Trying Groq fallback...');
      }

      if (groqKey.isNotEmpty) {
        return await _categorizeWithGroq(prompt, groqKey);
      }

      return 'Other';
    }
  }

  Future<String> _categorizeWithGroq(String prompt, String apiKey) async {
    try {
      final category = await runWithRetry(
        action: () async {
          final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
          final body = jsonEncode({
            'model': 'llama-3.1-8b-instant',
            'messages': [
              {'role': 'user', 'content': prompt}
            ],
            'temperature': 0.1,
          });

          final response = await http.post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: body,
          );

          if (response.statusCode == 429) {
            throw const GroqRateLimitException();
          }

          if (response.statusCode != 200) {
            throw Exception('Groq API returned status code ${response.statusCode}');
          }

          final data = jsonDecode(response.body);
          final content = data['choices'][0]['message']['content'] as String;
          return content.trim();
        },
        shouldRetry: (err) {
          if (err is GroqRateLimitException) return false;
          final errStr = err.toString().toLowerCase();
          return errStr.contains('socketexception') ||
              errStr.contains('timeout') ||
              errStr.contains('500') ||
              errStr.contains('503');
        },
      );

      return _normalizeCategory(category);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Groq reflection categorization failed: $e');
      }
      return 'Other';
    }
  }

  String _normalizeCategory(String text) {
    final clean = text.replaceAll(RegExp(r'[^\w\s\-]'), '').trim().toLowerCase();
    if (clean.contains('academic')) return 'Academic';
    if (clean.contains('career')) return 'Career';
    if (clean.contains('health')) return 'Health';
    if (clean.contains('personal growth')) return 'Personal Growth';
    if (clean.contains('relationship')) return 'Relationship';
    if (clean.contains('emotional well-being') || clean.contains('emotional wellbeing') || clean.contains('emotional')) return 'Emotional Well-being';
    return 'Other';
  }
}
