import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class SpeechService {
  final http.Client client;

  SpeechService({required this.client});

  Future<String> transcribeAudio(String filePath) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('GROQ_API_KEY is not set in .env');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/audio/transcriptions');

    int retries = 3;
    while (retries > 0) {
      try {
        final request = http.MultipartRequest('POST', url)
          ..headers['Authorization'] = 'Bearer $apiKey'
          ..fields['model'] = 'whisper-large-v3'
          ..fields['response_format'] = 'json';

        if (kIsWeb) {
          final responseBytes = await client.get(Uri.parse(filePath));
          final file = http.MultipartFile.fromBytes(
            'file',
            responseBytes.bodyBytes,
            filename: 'audio.m4a',
          );
          request.files.add(file);
        } else {
          request.files.add(await http.MultipartFile.fromPath('file', filePath));
        }

        final response = await client.send(request).timeout(const Duration(seconds: 30));
        
        final responseData = await response.stream.bytesToString();

        if (response.statusCode == 200) {
          final jsonMap = jsonDecode(responseData);
          return jsonMap['text'] as String;
        } else {
          throw Exception('Failed to transcribe audio. Status: ${response.statusCode}, Body: $responseData');
        }
      } catch (e) {
        retries--;
        if (retries == 0) {
          throw Exception('Transcription failed after 3 attempts: ${e.toString()}');
        }
        await Future.delayed(const Duration(seconds: 2));
      }
    }
    
    throw Exception('Unexpected error in transcription');
  }
}
