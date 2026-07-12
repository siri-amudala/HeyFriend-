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

  Future<List<Memory>> extractMemories(List<Message> newMessages, String userId, List<Memory> existingMemories) async {
    if (newMessages.isEmpty) return [];

    final conversationText = newMessages.map((m) {
      final sender = m.sender == SenderType.user ? "User" : "AI";
      return "$sender: ${m.text}";
    }).join('\n');

    String existingMemoriesSection = '';
    if (existingMemories.isNotEmpty) {
      existingMemoriesSection = '\nExisting User Memories:\n' +
          existingMemories.map((m) => '- [${m.type.name}] ${m.description}').join('\n') + '\n';
    }

    final prompt = '''
Analyze the following conversation snippet and extract any new, meaningful long-term memories about the User. 

CRITICAL INSTRUCTIONS:
- Extract ONLY permanent or long-term facts:
  * Goals (Academic, Career, Health, Personal Development, etc.)
  * Habits (Routines, recurring actions, schedules)
  * Important Life Events (Achievements, milestones, plans, major occurrences)
  * Relationships (Friends, family members, colleagues, pets and user's relation to them)
  * Preferences (Likes, dislikes, core values, favorite things)
- STRICTLY IGNORE:
  * Greetings and small talk ("How are you", "Good morning", "Hey friend")
  * Temporary or transient statements ("I am tired right now", "It is raining today", "I'm going to eat lunch now")
  * Empty pleasantries, filler comments, or conversational loops.
- PREVENT DUPLICATES:
  $existingMemoriesSection
  * Do NOT extract any memory that is already recorded in the "Existing User Memories" list above.
  * If a memory is already present or covers the same fact (even in different wording), do NOT extract it. Only extract completely new, non-overlapping information.

If there are no new meaningful long-term memories, output an empty JSON array `[]`.
Otherwise, output a JSON array of objects with the following keys:
- "title": A short summary of the memory (e.g., "Goal: Learn Telugu", "Relation: Amit (Friend)")
- "type": One of ["goal", "relationship", "preference", "event", "other"] (Map habits to "preference" or "event")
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

  Future<String?> generateConversationSummary(List<Message> messages) async {
    if (messages.isEmpty) return null;

    final conversationText = messages.map((m) {
      final sender = m.sender == SenderType.user ? "User" : "AI";
      return "$sender: ${m.text}";
    }).join('\n');

    final prompt = '''
Analyze the following conversation and write a very brief, concise 1-2 sentence summary of what has been discussed so far.
Focus on the main topics, user's emotional state, and any key decisions or agreements made.
Do not write a long essay. Keep it under 50 words.

Conversation:
$conversationText

Return ONLY the summary text.
''';

    final groqKey = dotenv.env['GROQ_API_KEY'] ?? '';

    if (_model != null) {
      try {
        final response = await _model!.generateContent([Content.text(prompt)]);
        return response.text?.trim();
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Gemini Conversation Summary Error: $e. Trying Groq fallback...');
        }
      }
    }

    if (groqKey.isNotEmpty) {
      try {
        final text = await _generateSummaryWithGroq(prompt, groqKey);
        return text.trim();
      } catch (groqErr) {
        if (kDebugMode) {
          debugPrint('Groq Fallback Conversation Summary Error: $groqErr');
        }
      }
    }

    return null;
  }

  Future<String> _generateSummaryWithGroq(String prompt, String apiKey) async {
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

  List<Memory> getRelevantMemories({
    required List<Memory> allMemories,
    required String currentMessage,
    required List<Message> history,
  }) {
    if (allMemories.isEmpty) return [];

    // Compile recent text to check against
    final recentText = (history.map((m) => m.text ?? '').join(' ') + ' ' + currentMessage).toLowerCase();

    // Clean and split text into lowercase words
    final words = recentText
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 3)
        .toSet();

    // Filter out common English/Telugu/Hindi conversational filler words (stopwords) to prevent false matches
    final stopWords = {
      'just', 'that', 'this', 'with', 'from', 'have', 'your', 'their', 'them',
      'they', 'what', 'some', 'about', 'here', 'there', 'when', 'then', 'would',
      'could', 'should', 'more', 'than', 'also', 'will', 'very', 'much', 'make',
      'know', 'think', 'feel', 'well', 'going', 'doing', 'done', 'want', 'like',
      'good', 'back', 'time', 'even', 'about', 'some', 'other', 'them', 'then',
      'because', 'really', 'something', 'everything', 'anything', 'nothing',
      'nenu', 'nuvvu', 'cheppu', 'unnavu', 'undhi', 'kuda', 'kudaa',
      'kya', 'aur', 'bhi', 'hai', 'tha', 'raha', 'gaya', 'hoga', 'rahe'
    };
    words.removeAll(stopWords);

    final scoredMemories = allMemories.map((mem) {
      double score = 0;
      final memTitle = mem.title.toLowerCase();
      final memDesc = mem.description.toLowerCase();
      final memType = mem.type.name.toLowerCase();

      // Category matching bonus
      if (recentText.contains('goal') || recentText.contains('aim') || recentText.contains('plan')) {
        if (memType == 'goal') score += 2.0;
      }
      if (recentText.contains('friend') || recentText.contains('family') || recentText.contains('mother') || recentText.contains('father') || recentText.contains('brother') || recentText.contains('sister') || recentText.contains('mom') || recentText.contains('dad')) {
        if (memType == 'relationship') score += 2.0;
      }
      if (recentText.contains('like') || recentText.contains('prefer') || recentText.contains('love') || recentText.contains('hate') || recentText.contains('favorite')) {
        if (memType == 'preference') score += 2.0;
      }

      // Keyword matching
      for (final word in words) {
        if (memTitle.contains(word)) score += 3.0;
        if (memDesc.contains(word)) score += 1.5;
      }

      return _ScoredMemory(mem, score);
    }).toList();

    // Sort by score descending
    scoredMemories.sort((a, b) => b.score.compareTo(a.score));

    // Retrieve memories with positive score only (greater than 0)
    final matched = scoredMemories
        .where((sm) => sm.score > 0.0)
        .map((sm) => sm.memory)
        .toList();

    // Limit to top 5 relevant memories, or empty if no relevant matches found
    if (matched.isNotEmpty) {
      return matched.length > 5 ? matched.sublist(0, 5) : matched;
    }

    return [];
  }
}

class _ScoredMemory {
  final Memory memory;
  final double score;
  _ScoredMemory(this.memory, this.score);
}
