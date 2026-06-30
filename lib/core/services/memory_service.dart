import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import '../../features/chat/domain/entities/message.dart';
import '../../features/memory/domain/entities/memory.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

class MemoryService {
  GenerativeModel? _model;
  final String _apiKey;

  MemoryService() : _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '' {
    if (_apiKey.isNotEmpty) {
      try {
        _model = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: _apiKey,
          generationConfig: GenerationConfig(
            temperature: 0.2, // Low temperature for factual extraction
          ),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to initialize Gemini Model in MemoryService: $e');
        }
      }
    }
  }

  Future<List<Memory>> extractMemories(List<Message> newMessages, String userId) async {
    if (newMessages.isEmpty) return [];

    final conversationText = newMessages.map((m) {
      final sender = m.sender == SenderType.user ? "User" : "AI";
      return "$sender: ${m.text}";
    }).join('\n');

    final prompt = '''
Analyze the following conversation snippet and extract any new, permanent or long-term memories about the User. 
Look for:
- Goals (Academic, Career, Health, Personal Development, etc.)
- Relationships (Friends, Family, Colleagues mentioned)
- Preferences (Likes, dislikes, favorites, habits)
- Important Life Events (Past achievements, future plans)

If there are no new memories, output an empty JSON array `[]`.
Otherwise, output a JSON array of objects with the following keys:
- "title": A short summary of the memory
- "type": One of ["goal", "relationship", "preference", "event", "achievement", "other"]
- "description": Detailed description of the memory

Conversation:
$conversationText

Return ONLY valid JSON.
''';

    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    // Try Gemini if initialized
    if (_model != null) {
      try {
        final response = await _model!.generateContent([Content.text(prompt)]);
        final text = response.text ?? '';
        return _parseMemories(text, userId);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Gemini Memory Extraction Error: $e. Trying Groq fallback...');
        }
      }
    }

    // Fallback to Groq
    if (groqKey.isNotEmpty) {
      try {
        final text = await _extractMemoriesWithGroq(prompt, groqKey);
        return _parseMemories(text, userId);
      } catch (groqErr) {
        if (kDebugMode) {
          debugPrint('Groq Fallback Memory Extraction Error: $groqErr');
        }
      }
    }

    return [];
  }

  Future<String> _extractMemoriesWithGroq(String prompt, String apiKey) async {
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

  List<Memory> _parseMemories(String text, String userId) {
    // Clean up markdown json tags if present
    final jsonStr = text.replaceAll('```json', '').replaceAll('```', '').trim();
    if (jsonStr.isEmpty || jsonStr == '[]') return [];

    try {
      final List<dynamic> parsed = jsonDecode(jsonStr);
      return parsed.map((item) {
        final String typeStr = item['type']?.toString().toLowerCase() ?? 'other';
        MemoryType type = MemoryType.other;
        switch (typeStr) {
          case 'goal': type = MemoryType.goal; break;
          case 'relationship': type = MemoryType.relationship; break;
          case 'preference': type = MemoryType.preference; break;
          case 'event': type = MemoryType.event; break;
          case 'achievement': type = MemoryType.achievement; break;
        }

        return Memory(
          id: const Uuid().v4(),
          userId: userId,
          title: item['title'] ?? 'Extracted Memory',
          type: type,
          description: item['description'] ?? '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to parse memories JSON: $e');
      }
      return [];
    }
  }
}
