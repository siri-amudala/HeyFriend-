import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

class AudioStorageService {
  final SupabaseClient _supabaseClient;
  final http.Client _httpClient;

  AudioStorageService({SupabaseClient? supabaseClient, http.Client? httpClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client,
        _httpClient = httpClient ?? http.Client();

  Future<String> uploadAudio(String filePath, String userId, String conversationId) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_recording.m4a';
    final storagePath = '$userId/$conversationId/$fileName';

    if (kIsWeb) {
      final response = await _httpClient.get(Uri.parse(filePath));
      final bytes = response.bodyBytes;
      await _supabaseClient.storage.from('audio_messages').uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: 'audio/x-m4a',
            ),
          );
    } else {
      final file = File(filePath);
      await _supabaseClient.storage.from('audio_messages').upload(
            storagePath,
            file,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: 'audio/x-m4a',
            ),
          );
    }

    final publicUrl = _supabaseClient.storage
        .from('audio_messages')
        .getPublicUrl(storagePath);

    return publicUrl;
  }
}
