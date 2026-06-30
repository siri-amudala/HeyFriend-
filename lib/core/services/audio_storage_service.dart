import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class AudioStorageService {
  final SupabaseClient _supabaseClient;

  AudioStorageService({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Future<String> uploadAudio(String filePath, String userId, String conversationId) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_recording.m4a';
    final storagePath = '$userId/$conversationId/$fileName';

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

    final publicUrl = _supabaseClient.storage
        .from('audio_messages')
        .getPublicUrl(storagePath);

    return publicUrl;
  }
}
