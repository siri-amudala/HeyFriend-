// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, unnecessary_import
import 'dart:convert';
import 'dart:io';
import 'dart:js' as js;
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import '../utils/blob_url_creator.dart';

class TtsService {
  final String apiKey;
  final String voiceId = '21m00Tcm4TlvDq8ikWAM'; // Rachel voice
  final String modelId = 'eleven_multilingual_v2';

  TtsService({required this.apiKey});

  Future<String?> generateSpeech(String text) async {
    // 1. Remove emojis so they are not read aloud (e.g. "smiling face")
    final emojiRegex = RegExp(
      r'[\u{1F600}-\u{1F64F}\u{1F300}-\u{1F5FF}\u{1F680}-\u{1F6FF}\u{1F700}-\u{1F77F}\u{1F780}-\u{1F7FF}\u{1F800}-\u{1F8FF}\u{1F900}-\u{1F9FF}\u{1FA00}-\u{1FA6F}\u{1FA70}-\u{1FAFF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}\u{1F1E6}-\u{1F1FF}\u{1F170}-\u{1F251}\u{1F004}\u{1F018}-\u{1F0F5}]',
      unicode: true,
    );
    final cleanText = text.replaceAll(emojiRegex, '').trim();

    // 2. Detect language to use correct voice/locale
    String lang = 'en-US';
    if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(cleanText)) {
      lang = 'te-IN'; // Telugu (India)
    } else if (RegExp(r'[\u0900-\u097F]').hasMatch(cleanText)) {
      lang = 'hi-IN'; // Hindi (India)
    }

    // Try ElevenLabs first if API key is configured and not placeholder
    if (apiKey.isNotEmpty && 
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

    // Fallback: Fetch audio from Google Translate TTS API (supports high-quality online Telugu and Hindi)
    return await _generateGoogleTts(cleanText, lang);
  }

  Future<String?> _generateGoogleTts(String text, String lang) async {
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

    // Last Resort Fallback: Browser native SpeechSynthesis (Web Speech API)
    if (kIsWeb) {
      _speakBrowser(text, lang);
    }
    return null;
  }

  Future<String?> _handleAudioBytes(Uint8List bytes) async {
    if (kIsWeb) {
      return BlobUrlCreator.createBlobUrl(bytes, 'audio/mpeg');
    } else {
      // Save the audio bytes to a temporary file
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/${const Uuid().v4()}.mp3';
      final file = File(filePath);
      await file.writeAsBytes(bytes);
      return filePath;
    }
  }

  void _speakBrowser(String text, String lang) {
    if (kIsWeb) {
      try {
        final synth = js.context['speechSynthesis'];
        if (synth != null) {
          // Cancel any ongoing speech synthesis first
          synth.callMethod('cancel');
          final utterance = js.JsObject(js.context['SpeechSynthesisUtterance'], [text]);
          utterance['lang'] = lang;

          // Attempt to find and set a matching browser native voice (e.g. te-IN or hi-IN)
          final voices = synth.callMethod('getVoices');
          if (voices != null) {
            final length = voices['length'] as int;
            js.JsObject? matchedVoice;
            
            // Try exact match first
            for (var i = 0; i < length; i++) {
              final voice = voices[i] as js.JsObject;
              final voiceLang = voice['lang'] as String;
              if (voiceLang.toLowerCase() == lang.toLowerCase()) {
                matchedVoice = voice;
                break;
              }
            }
            
            // Try prefix match (e.g. 'te' or 'hi') if exact match not found
            if (matchedVoice == null) {
              final langPrefix = lang.split('-')[0].toLowerCase();
              for (var i = 0; i < length; i++) {
                final voice = voices[i] as js.JsObject;
                final voiceLang = voice['lang'] as String;
                if (voiceLang.toLowerCase().startsWith(langPrefix)) {
                  matchedVoice = voice;
                  break;
                }
              }
            }

            if (matchedVoice != null) {
              utterance['voice'] = matchedVoice;
            }
          }

          synth.callMethod('speak', [utterance]);
        }
      } catch (e) {
        debugPrint('Web Speech Synthesis failed: $e');
      }
    }
  }
}
