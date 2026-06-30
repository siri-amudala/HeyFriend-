import 'package:audioplayers/audioplayers.dart';
import 'audio_playback_service.dart';
import 'tts_service.dart';

class AudioPlayerManager {
  final AudioPlaybackService _audioPlaybackService;
  final TtsService _ttsService;

  AudioPlayerManager(this._audioPlaybackService, this._ttsService);

  Stream<PlayerState> get onPlayerStateChanged => _audioPlaybackService.onPlayerStateChanged;
  Stream<Duration> get onPositionChanged => _audioPlaybackService.onPositionChanged;
  Stream<Duration> get onDurationChanged => _audioPlaybackService.onDurationChanged;

  Future<void> playSpeech(String filePath) async {
    await _audioPlaybackService.playFromPath(filePath);
  }

  Future<void> playAudioUrl(String url) async {
    await _audioPlaybackService.playFromUrl(url);
  }

  Future<void> pause() async {
    await _audioPlaybackService.pause();
  }

  Future<void> stop() async {
    await _audioPlaybackService.stop();
    await _ttsService.stop();
  }

  Future<void> seek(Duration position) async {
    await _audioPlaybackService.seek(position);
  }

  void dispose() {
    _audioPlaybackService.dispose();
  }
}
