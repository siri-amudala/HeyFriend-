import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../utils/api_error_handler.dart';

class InsightsGenerator {
  final String _apiKey;

  InsightsGenerator({String? apiKey}) : _apiKey = (apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '').trim();

  Future<Map<String, String>> generateInsights({
    required int totalConversations,
    required int totalGoals,
    required int completedGoals,
    required Map<String, int> emotionDistribution,
  }) async {
    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    // Convert emotion map to readable text
    final emotionsList = emotionDistribution.entries.map((e) => '${e.key}: ${e.value} times').join(', ');
    final emotionsSummaryText = emotionsList.isEmpty ? 'No emotions logged yet.' : emotionsList;

    final prompt = '''
You are an expert mental health AI data analyst.
Analyze the following statistical activity and mental wellness logs for the user:

- Total Conversations: $totalConversations
- Total Goals Logged: $totalGoals
- Completed Goals: $completedGoals
- Emotion Frequencies Detected: $emotionsSummaryText

Analyze this data and generate three summaries:
1. "monthlyEmotionalSummary": A warm, encouraging monthly summary of their emotional trends, overall mood, and frequency distribution (e.g. noting if they felt Happy or Stress most often and what that might mean). (1-2 paragraphs)
2. "goalAchievementSummary": Actionable feedback, recommendations, and supportive coaching advice on their goal progress and completion rate (e.g., how to keep momentum or how to progress on pending goals). (1-2 paragraphs)
3. "stressTriggerAnalysis": An analysis of possible stress triggers and triggers of anxious/sad states based on their emotional records, with practical coping strategies. (1-2 paragraphs)

Return your response in EXACTLY the following JSON format. Ensure all quotes are escaped properly and no markdown wrap is present.

{
  "monthlyEmotionalSummary": "Your emotional summary here...",
  "goalAchievementSummary": "Your goal achievement feedback here...",
  "stressTriggerAnalysis": "Your stress trigger analysis here..."
}

Do not include any introduction, explanations, or backticks around the JSON. Return only the JSON string.
''';

    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      return _generateWithGroq(prompt, groqKey);
    }

    if (_apiKey.isEmpty) {
      return _getDefaultInsights();
    }

    try {
      final jsonResponse = await runWithRetry(
        action: () async {
          final model = GenerativeModel(
            model: 'gemini-2.5-flash',
            apiKey: _apiKey,
            generationConfig: GenerationConfig(
              temperature: 0.3,
            ),
          );

          final response = await model.generateContent([Content.text(prompt)]);
          return response.text?.trim() ?? '';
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

      return _parseJsonInsights(jsonResponse);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini insights generation failed: $e. Trying Groq fallback...');
      }

      if (groqKey.isNotEmpty) {
        return await _generateWithGroq(prompt, groqKey);
      }

      return _getDefaultInsights();
    }
  }

  Future<Map<String, String>> _generateWithGroq(String prompt, String apiKey) async {
    try {
      final jsonResponse = await runWithRetry(
        action: () async {
          final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
          final body = jsonEncode({
            'model': 'llama-3.1-8b-instant',
            'messages': [
              {'role': 'user', 'content': prompt}
            ],
            'temperature': 0.3,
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
          return (data['choices'][0]['message']['content'] as String).trim();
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

      return _parseJsonInsights(jsonResponse);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Groq insights generation failed: $e');
      }
      return _getDefaultInsights();
    }
  }

  Map<String, String> _parseJsonInsights(String text) {
    try {
      // Strip out markdown formatting if present
      String cleanText = text;
      if (cleanText.startsWith('```json')) {
        cleanText = cleanText.substring(7);
      } else if (cleanText.startsWith('```')) {
        cleanText = cleanText.substring(3);
      }
      if (cleanText.endsWith('```')) {
        cleanText = cleanText.substring(0, cleanText.length - 3);
      }
      cleanText = cleanText.trim();

      final data = jsonDecode(cleanText) as Map<String, dynamic>;
      return {
        'monthlyEmotionalSummary': data['monthlyEmotionalSummary']?.toString() ?? 'No emotional summary available.',
        'goalAchievementSummary': data['goalAchievementSummary']?.toString() ?? 'No goal achievement details available.',
        'stressTriggerAnalysis': data['stressTriggerAnalysis']?.toString() ?? 'No stress trigger analysis available.',
      };
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to parse insights JSON: $e. Using regex fallback...');
      }
      return _parseRegexInsights(text);
    }
  }

  Map<String, String> _parseRegexInsights(String text) {
    final emotionalRegex = RegExp(r'"monthlyEmotionalSummary"\s*:\s*"([^"]+)"');
    final goalRegex = RegExp(r'"goalAchievementSummary"\s*:\s*"([^"]+)"');
    final stressRegex = RegExp(r'"stressTriggerAnalysis"\s*:\s*"([^"]+)"');

    final emotionalMatch = emotionalRegex.firstMatch(text);
    final goalMatch = goalRegex.firstMatch(text);
    final stressMatch = stressRegex.firstMatch(text);

    return {
      'monthlyEmotionalSummary': emotionalMatch?.group(1) ?? 'Your emotional summary is being calculated as you chat more with HeyFriend.',
      'goalAchievementSummary': goalMatch?.group(1) ?? 'Goal achievement guidelines and progress suggestions will display here.',
      'stressTriggerAnalysis': stressMatch?.group(1) ?? 'Stress triggers and coping strategies will be analyzed as emotion records accumulate.',
    };
  }

  Map<String, String> _getDefaultInsights() {
    return {
      'monthlyEmotionalSummary': 'Start sharing your feelings in chat! Once you log details, we will build a personalized report mapping your emotional trends.',
      'goalAchievementSummary': 'No active goals listed yet. Set targets in the Goals dashboard to track progress and receive customized coaching tips.',
      'stressTriggerAnalysis': 'No stress indicators detected. Sharing details about your stressful moments in conversations helps identify triggers.',
    };
  }
}
