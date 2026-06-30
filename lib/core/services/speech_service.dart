import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../utils/api_error_handler.dart';

class SpeechService {
  final http.Client client;

  SpeechService({required this.client});

  Future<String> transcribeAudio(String filePath) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Configuration error: Speech recognition key is missing.');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions');

    int retries = 3;
    while (retries > 0) {
      try {
        final request = http.MultipartRequest('POST', url)
          ..headers['Authorization'] = 'Bearer $apiKey'
          ..fields['model'] = 'whisper-large-v3'
          ..fields['response_format'] = 'json';

        request.files.add(await http.MultipartFile.fromPath('file', filePath));

        final response = await client.send(request).timeout(const Duration(seconds: 30));
        final responseData = await response.stream.bytesToString();

        if (response.statusCode == 200) {
          final jsonMap = jsonDecode(responseData);
          return jsonMap['text'] as String;
        } else {
          if (response.statusCode == 429 || isGroqRateLimitExceeded(responseData)) {
            throw const GroqRateLimitException();
          }
          throw Exception('Transcription failed with status: ${response.statusCode}');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Speech transcription failed: $e. Retries remaining: ${retries - 1}');
        }
        if (e is GroqRateLimitException) {
          // Rethrow the rate limit exception directly so the user gets the rate limit error message
          rethrow;
        }
        retries--;
        if (retries == 0) {
          final errStr = e.toString().toLowerCase();
          if (errStr.contains('socketexception') || errStr.contains('timeout')) {
            throw Exception('Connection timed out. Please check your internet connection.');
          }
          throw Exception('Unable to process voice input. Please try again.');
        }
        // Wait a short delay before retrying
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    
    throw Exception('Unable to process voice input. Please try again.');
  }
}
