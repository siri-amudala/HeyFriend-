import 'package:audioplayers/audioplayers.dart';

class AudioPlaybackService {
  final AudioPlayer _audioPlayer;

  AudioPlaybackService({AudioPlayer? audioPlayer}) 
    : _audioPlayer = audioPlayer ?? AudioPlayer();

  Stream<PlayerState> get onPlayerStateChanged => _audioPlayer.onPlayerStateChanged;
  Stream<Duration> get onPositionChanged => _audioPlayer.onPositionChanged;
  Stream<Duration> get onDurationChanged => _audioPlayer.onDurationChanged;

  Future<void> playFromPath(String filePath) async {
    await _audioPlayer.play(DeviceFileSource(filePath));
  }

  Future<void> playFromUrl(String url) async {
    await _audioPlayer.play(UrlSource(url));
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
  }

  Future<void> seek(Duration position) async {
    await _audioPlayer.seek(position);
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}
