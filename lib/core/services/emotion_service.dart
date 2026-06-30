import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import '../utils/api_error_handler.dart';

class EmotionService {
  final String _apiKey;

  EmotionService({String? apiKey}) : _apiKey = (apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '').trim();

  Future<Map<String, String>> detectEmotion(String text) async {
    if (text.isEmpty) {
      return {'emotion': 'Neutral', 'intensity': 'Low'};
    }

    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';
    final prompt = '''
You are an expert AI sentiment analyzer. 
Analyze the emotion of the user's input conversation text.
Select the primary emotion from the following list ONLY:
['Happy', 'Sad', 'Angry', 'Stressed', 'Anxious', 'Neutral']

Note: If they sound excited or joyful, map it to 'Happy'. If they sound worried or fearful, map it to 'Anxious'. If they sound overwhelmed or frustrated, map it to 'Stressed'.

Also select the emotional intensity from:
['Low', 'Medium', 'High']

Output your answer as a JSON object with keys "emotion" and "intensity".
Examples:
User text: "I had such a great day today! I'm so happy."
Response: {"emotion": "Happy", "intensity": "High"}

User text: "I don't know what to do. I feel so overwhelmed with exams."
Response: {"emotion": "Stressed", "intensity": "Medium"}

User text: "What's the weather today?"
Response: {"emotion": "Neutral", "intensity": "Low"}

Do not include any explanation or other text. Return ONLY the JSON object.
''';

    // If Gemini key is empty but Groq is available, go straight to Groq fallback
    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      return _detectEmotionWithGroqWithRetry('$prompt\nUser text: "$text"', groqKey);
    }

    if (_apiKey.isEmpty) {
      return {'emotion': 'Neutral', 'intensity': 'Low'};
    }

    try {
      final jsonResponse = await runWithRetry(
        action: () async {
          final model = GenerativeModel(
            model: 'gemini-2.5-flash',
            apiKey: _apiKey,
            generationConfig: GenerationConfig(
              temperature: 0.1, // low temp for extraction
              responseMimeType: 'application/json',
            ),
          );

          final response = await model.generateContent([Content.text('$prompt\nUser text: "$text"')]);
          final responseText = response.text ?? '';
          if (responseText.isEmpty) {
            throw Exception('Gemini returned an empty emotion analysis response.');
          }
          return responseText;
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

      return _parseResponse(jsonResponse);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gemini emotion detection failed: $e. Trying Groq fallback...');
      }

      if (groqKey.isNotEmpty) {
        return await _detectEmotionWithGroqWithRetry('$prompt\nUser text: "$text"', groqKey);
      }

      return {'emotion': 'Neutral', 'intensity': 'Low'};
    }
  }

  Future<Map<String, String>> _detectEmotionWithGroqWithRetry(String prompt, String apiKey) async {
    try {
      final jsonResponse = await runWithRetry(
        action: () async {
          final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
          final body = jsonEncode({
            'model': 'llama-3.1-8b-instant',
            'messages': [
              {'role': 'user', 'content': prompt}
            ],
            'temperature': 0.1,
            'response_format': {'type': 'json_object'},
          });

          final response = await http.post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
              'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
            },
            body: body,
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            return data['choices'][0]['message']['content'] as String;
          } else {
            throw Exception('Groq API Error: ${response.statusCode}');
          }
        },
        shouldRetry: (err) {
          final errStr = err.toString().toLowerCase();
          return errStr.contains('socketexception') ||
              errStr.contains('timeout') ||
              errStr.contains('500') ||
              errStr.contains('503') ||
              errStr.contains('429');
        },
      );

      return _parseResponse(jsonResponse);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Groq emotion detection failed: $e');
      }
      return {'emotion': 'Neutral', 'intensity': 'Low'};
    }
  }

  Map<String, String> _parseResponse(String text) {
    try {
      final cleanedText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> parsed = jsonDecode(cleanedText);
      
      String emotion = parsed['emotion']?.toString() ?? 'Neutral';
      String intensity = parsed['intensity']?.toString() ?? 'Low';

      // Clean/Normalize outputs to match exactly DB check constraints
      final allowedEmotions = ['Happy', 'Sad', 'Angry', 'Stressed', 'Anxious', 'Neutral'];
      final allowedIntensities = ['Low', 'Medium', 'High'];

      // Title-case normalization
      emotion = emotion.trim();
      if (emotion.isNotEmpty) {
        emotion = '${emotion[0].toUpperCase()}${emotion.substring(1).toLowerCase()}';
      } else {
        emotion = 'Neutral';
      }

      intensity = intensity.trim();
      if (intensity.isNotEmpty) {
        intensity = '${intensity[0].toUpperCase()}${intensity.substring(1).toLowerCase()}';
      } else {
        intensity = 'Low';
      }

      if (!allowedEmotions.contains(emotion)) {
        emotion = 'Neutral';
      }
      if (!allowedIntensities.contains(intensity)) {
        intensity = 'Low';
      }

      return {'emotion': emotion, 'intensity': intensity};
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to parse emotion JSON: $e. Response was: $text');
      }
      return {'emotion': 'Neutral', 'intensity': 'Low'};
    }
  }
}
