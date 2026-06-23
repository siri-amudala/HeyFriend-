import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AudioRecordingService {
  final AudioRecorder _audioRecorder;

  AudioRecordingService({AudioRecorder? audioRecorder}) 
    : _audioRecorder = audioRecorder ?? AudioRecorder();

  Future<bool> requestPermission() async {
    return await _audioRecorder.hasPermission();
  }

  Future<String?> startRecording() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) {
      throw Exception('Microphone permission not granted');
    }

    String filePath = '';
    if (!kIsWeb) {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'recording_${DateTime.now().millisecondsSinceEpoch}.m4a';
      filePath = '${directory.path}/$fileName';
    }

    await _audioRecorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: filePath,
    );

    return filePath;
  }

  Future<String?> stopRecording() async {
    return await _audioRecorder.stop();
  }

  Future<void> cancelRecording() async {
    await _audioRecorder.cancel();
  }

  Future<bool> isRecording() async {
    return await _audioRecorder.isRecording();
  }

  void dispose() {
    _audioRecorder.dispose();
  }
}
