import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final String apiKey;
  final String voiceId = '21m00Tcm4TlvDq8ikWAM'; // Rachel voice
  final String modelId = 'eleven_multilingual_v2';
  final FlutterTts _flutterTts = FlutterTts();

  TtsService({required this.apiKey});

  Future<String?> generateSpeech(String text, {String? languageCode, String? emotion}) async {
    // 1. Remove emojis so they are not read aloud (e.g. "smiling face")
    final emojiRegex = RegExp(
      r'[\u{1F600}-\u{1F64F}\u{1F300}-\u{1F5FF}\u{1F680}-\u{1F6FF}\u{1F700}-\u{1F77F}\u{1F780}-\u{1F7FF}\u{1F800}-\u{1F8FF}\u{1F900}-\u{1F9FF}\u{1FA00}-\u{1FA6F}\u{1FA70}-\u{1FAFF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}\u{1F1E6}-\u{1F1FF}\u{1F170}-\u{1F251}\u{1F004}\u{1F018}-\u{1F0F5}]',
      unicode: true,
    );
    final cleanText = text.replaceAll(emojiRegex, '').trim();

    // 2. Detect/Determine language to use correct voice/locale
    String lang = languageCode ?? 'en-US';
    if (languageCode == null) {
      if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(cleanText)) {
        lang = 'te-IN'; // Telugu (India)
      } else if (RegExp(r'[\u0900-\u097F]').hasMatch(cleanText)) {
        lang = 'hi-IN'; // Hindi (India)
      }
    }

    // Try ElevenLabs first if API key is configured and not placeholder, but only for English
    if (lang == 'en-US' &&
        apiKey.isNotEmpty && 
        !apiKey.toLowerCase().contains('placeholder') && 
        !apiKey.toLowerCase().contains('your-')) {
      try {
        final url = Uri.parse('https://api.elevenlabs.io/v1/text-to-speech/$voiceId');
        final response = await http.post(
          url,
          headers: {
            'xi-api-key': apiKey,
            'Content-Type': 'application/json',
            'Accept': 'audio/mpeg',
          },
          body: jsonEncode({
            'text': cleanText,
            'model_id': modelId,
            'voice_settings': {
              'stability': 0.5,
              'similarity_boost': 0.75,
              'style': 0.0,
              'use_speaker_boost': true,
            }
          }),
        );

        if (response.statusCode == 200) {
          return await _handleAudioBytes(response.bodyBytes);
        } else {
          debugPrint('ElevenLabs API Error: ${response.statusCode} - ${response.body}. Falling back to Google TTS...');
        }
      } catch (e) {
        debugPrint('Exception in ElevenLabs TtsService: $e. Falling back to Google TTS...');
      }
    }

    // Fallback/Direct: Fetch audio from Google Translate TTS API (supports high-quality online Telugu and Hindi)
    return await _generateGoogleTts(cleanText, lang, emotion: emotion);
  }

  Future<String?> _generateGoogleTts(String text, String lang, {String? emotion}) async {
    try {
      final encodedText = Uri.encodeComponent(text);
      final url = Uri.parse('https://translate.google.com/translate_tts?ie=UTF-8&tl=$lang&client=tw-ob&q=$encodedText');

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        },
      );

      if (response.statusCode == 200) {
        return await _handleAudioBytes(response.bodyBytes);
      } else {
        debugPrint('Google Translate TTS API Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Exception in Google Translate TTS: $e');
    }

    // Last Resort Fallback: Mobile native SpeechSynthesis
    await _speakMobile(text, lang, emotion: emotion);
    return null;
  }

  Future<String?> _handleAudioBytes(Uint8List bytes) async {
    // Save the audio bytes to a temporary file
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/${const Uuid().v4()}.mp3';
    final file = File(filePath);
    await file.writeAsBytes(bytes);
    return filePath;
  }

  Future<void> _speakMobile(String text, String lang, {String? emotion}) async {
    try {
      await _flutterTts.setLanguage(lang);
      
      // Dynamic pitch and speech rate based on emotion
      double pitch = 1.0;
      double rate = 0.5; // default
      
      if (emotion != null) {
        final lowerEmotion = emotion.toLowerCase();
        if (lowerEmotion == 'stressed' || lowerEmotion == 'anxious' || lowerEmotion == 'sad') {
          rate = 0.40;  // slower, calming pace
          pitch = 0.95; // slightly deeper, soothing tone
        } else if (lowerEmotion == 'happy') {
          rate = 0.55;  // slightly faster, energetic pace
          pitch = 1.05; // slightly higher, bright tone
        } else if (lowerEmotion == 'angry') {
          rate = 0.45;  // slightly slower, calm/measured
          pitch = 0.90; // lower pitch
        }
      }
      
      await _flutterTts.setPitch(pitch);
      await _flutterTts.setSpeechRate(rate);
      await _flutterTts.setVolume(1.0); // Set volume to maximum (1.0)
      await _flutterTts.speak(text);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Mobile TTS failed: $e');
      }
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint('Error stopping native TTS: $e');
    }
  }
}
