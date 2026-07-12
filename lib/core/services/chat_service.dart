import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import '../../../features/chat/domain/entities/message.dart';
import '../utils/api_error_handler.dart';

class ChatService {
  final String _apiKey;

  ChatService({String? apiKey}) : _apiKey = (apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '').trim();

  Future<String> generateReply({
    required String systemPrompt,
    required List<Message> history,
    required String currentMessageText,
  }) async {
    final groqKey = (dotenv.env['GROQ_API_KEY'] ?? '').trim();

    // If Gemini key is empty but Groq is available, go straight to Groq
    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      final rawReply = await _generateReplyWithGroqWithRetry(
        systemPrompt: systemPrompt,
        history: history,
        currentMessageText: currentMessageText,
        apiKey: groqKey,
      );
      return _parseReply(rawReply);
    }

    if (_apiKey.isEmpty) {
      throw Exception('Configuration error: Gemini API key is missing.');
    }

    // Try Gemini with automatic retry for transient errors
    try {
      if (kDebugMode) {
        debugPrint('ChatService: Initiating Gemini reply. Key length: ${_apiKey.length}, Groq key length: ${groqKey.length}');
      }
      final rawReply = await runWithRetry(
        action: () async {
          final model = GenerativeModel(
            model: 'gemini-2.5-flash', // Using Gemini 2.5 Flash
            apiKey: _apiKey,
            systemInstruction: Content.system(systemPrompt),
          );

          // Map conversation message history to Google Generative AI Content objects
          final contents = history.map((msg) {
            final role = msg.sender == SenderType.user ? 'user' : 'model';
            return Content(role, [TextPart(msg.text ?? '')]);
          }).toList();

          // Add current user message
          contents.add(Content('user', [TextPart(currentMessageText)]));

          final response = await model.generateContent(contents);
          final text = response.text;
          if (text == null || text.isEmpty) {
            throw Exception('Gemini generated an empty response.');
          }
          return text;
        },
        shouldRetry: (err) {
          // If Gemini quota/rate limits are exceeded, switch to Groq immediately (do not retry Gemini)
          if (isGeminiQuotaExceeded(err)) {
            return false;
          }
          // Retry for transient connection or server issues
          final errStr = err.toString().toLowerCase();
          return errStr.contains('socketexception') ||
              errStr.contains('timeout') ||
              errStr.contains('500') ||
              errStr.contains('503') ||
              errStr.contains('unavailable');
        },
      );
      return _parseReply(rawReply);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ChatService: Gemini generation failed: $e');
      }

      // Fallback to Groq if available
      if (groqKey.isNotEmpty) {
        if (kDebugMode) {
          debugPrint('ChatService: Switching to Groq fallback due to Gemini error...');
        }
        try {
          final rawReply = await _generateReplyWithGroqWithRetry(
            systemPrompt: systemPrompt,
            history: history,
            currentMessageText: currentMessageText,
            apiKey: groqKey,
          );
          return _parseReply(rawReply);
        } catch (groqErr) {
          if (kDebugMode) {
            debugPrint('ChatService: Groq fallback failed: $groqErr');
          }
          rethrow;
        }
      }

      // If no Groq fallback is available, return clean user-facing error message
      if (isGeminiQuotaExceeded(e)) {
        throw const GroqRateLimitException(); // Translates to: "I'm temporarily busy. Please try again in a few moments."
      }
      throw Exception('Failed to generate a response. Please check your connection and try again. (Gemini Error: $e)');
    }
  }

  Future<String> _generateReplyWithGroqWithRetry({
    required String systemPrompt,
    required List<Message> history,
    required String currentMessageText,
    required String apiKey,
  }) async {
    try {
      return await runWithRetry(
        action: () => _generateReplyWithGroq(
          systemPrompt: systemPrompt,
          history: history,
          currentMessageText: currentMessageText,
          apiKey: apiKey,
        ),
        shouldRetry: (err) {
          // Retry for connection issues, timeouts, or transient server/rate-limiting errors
          final errStr = err.toString().toLowerCase();
          return errStr.contains('socketexception') ||
              errStr.contains('timeout') ||
              errStr.contains('500') ||
              errStr.contains('503') ||
              errStr.contains('429') ||
              errStr.contains('rate limit');
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Groq generation failed: $e');
      }
      if (isGroqRateLimitExceeded(e)) {
        throw const GroqRateLimitException();
      }
      throw Exception('Failed to generate a response. Please check your connection and try again.');
    }
  }

  Future<String> _generateReplyWithGroq({
    required String systemPrompt,
    required List<Message> history,
    required String currentMessageText,
    required String apiKey,
  }) async {
    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    
    final messages = <Map<String, String>>[];
    messages.add({'role': 'system', 'content': systemPrompt});
    
    for (final msg in history) {
      final role = msg.sender == SenderType.user ? 'user' : 'assistant';
      messages.add({'role': role, 'content': msg.text ?? ''});
    }
    messages.add({'role': 'user', 'content': currentMessageText});
    
    final body = jsonEncode({
      'model': 'llama-3.1-8b-instant',
      'messages': messages,
    });
    
    if (kDebugMode) {
      debugPrint('ChatService: Sending request to Groq API. URL: $url, Headers: Auth length ${apiKey.length}');
    }

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
      body: body,
    );
    
    if (kDebugMode) {
      debugPrint('ChatService: Groq API response status: ${response.statusCode}, body: ${response.body}');
    }

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else {
      if (response.statusCode == 429 || isGroqRateLimitExceeded(response.body)) {
        throw const GroqRateLimitException();
      }
      throw Exception('Groq API Error: ${response.statusCode} - ${response.body}');
    }
  }

  String _parseReply(String responseText) {
    if (responseText.isEmpty) return '';

    // Regex to match <reply>...</reply> tags (case-insensitive, matches across lines)
    final replyRegex = RegExp(r'<reply>(.*?)</reply>', caseSensitive: false, dotAll: true);
    final replyMatch = replyRegex.firstMatch(responseText);
    
    if (replyMatch != null) {
      return replyMatch.group(1)!.trim();
    }

    // Try fallback for <response>...</response>
    final responseRegex = RegExp(r'<response>(.*?)</response>', caseSensitive: false, dotAll: true);
    final responseMatch = responseRegex.firstMatch(responseText);
    if (responseMatch != null) {
      return responseMatch.group(1)!.trim();
    }

    // If tags are missing but <analysis> exists, clean it up
    String cleaned = responseText;
    final analysisRegex = RegExp(r'<analysis>.*?</analysis>', caseSensitive: false, dotAll: true);
    cleaned = cleaned.replaceAll(analysisRegex, '');

    final thoughtRegex = RegExp(r'<thought>.*?</thought>', caseSensitive: false, dotAll: true);
    cleaned = cleaned.replaceAll(thoughtRegex, '');

    // Strip any remaining XML-like tags
    cleaned = cleaned.replaceAll(RegExp(r'<[^>]*>'), '');

    return cleaned.trim();
  }
}
