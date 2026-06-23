import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import '../../../features/chat/domain/entities/message.dart';

class ChatService {
  final String _apiKey;

  ChatService({String? apiKey}) : _apiKey = apiKey ?? dotenv.env['GEMINI_API_KEY'] ?? '';

  Future<String> generateReply({
    required String systemPrompt,
    required List<Message> history,
    required String currentMessageText,
  }) async {
    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    // If Gemini key is empty but Groq is available, go straight to Groq
    if (_apiKey.isEmpty && groqKey.isNotEmpty) {
      return _generateReplyWithGroq(
        systemPrompt: systemPrompt,
        history: history,
        currentMessageText: currentMessageText,
        apiKey: groqKey,
      );
    }

    if (_apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY is not configured in the environment variables.');
    }

    try {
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
    } catch (e) {
      // Fallback to Groq if available
      if (groqKey.isNotEmpty) {
        try {
          return await _generateReplyWithGroq(
            systemPrompt: systemPrompt,
            history: history,
            currentMessageText: currentMessageText,
            apiKey: groqKey,
          );
        } catch (groqErr) {
          throw Exception('Gemini error: $e\nGroq fallback error: $groqErr');
        }
      }
      rethrow;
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
      throw Exception('Groq API Error: ${response.statusCode} - ${response.body}');
    }
  }
}
