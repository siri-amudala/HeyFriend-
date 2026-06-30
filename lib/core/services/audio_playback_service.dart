import 'package:audioplayers/audioplayers.dart';

class AudioPlaybackService {
  final AudioPlayer _audioPlayer;

  AudioPlaybackService({AudioPlayer? audioPlayer}) 
    : _audioPlayer = audioPlayer ?? AudioPlayer() {
    _initializeAudioPlayer();
  }

  void _initializeAudioPlayer() async {
    try {
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.speech,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playAndRecord,
          options: {
            AVAudioSessionOptions.defaultToSpeaker,
            AVAudioSessionOptions.mixWithOthers,
          },
        ),
      ));
    } catch (e) {
      // Ignored if setting context fails on some platform versions
    }
  }

  Stream<PlayerState> get onPlayerStateChanged => _audioPlayer.onPlayerStateChanged;
  Stream<Duration> get onPositionChanged => _audioPlayer.onPositionChanged;
  Stream<Duration> get onDurationChanged => _audioPlayer.onDurationChanged;

  Future<void> playFromPath(String filePath) async {
    await _audioPlayer.setVolume(1.0);
    await _audioPlayer.play(DeviceFileSource(filePath));
  }

  Future<void> playFromUrl(String url) async {
    await _audioPlayer.setVolume(1.0);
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
