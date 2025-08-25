import 'package:audioplayers/audioplayers.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';

class SoundProvider extends ChangeNotifier {
  final AudioPlayer _bgmPlayer = AudioPlayer();

  bool _isMuted = false;
  bool get isMuted => _isMuted;

  SoundProvider() {
    _init();
  }

  Future<void> _init() async {
    // --- Nhạc nền ---
    await _bgmPlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.game,
          audioFocus: AndroidAudioFocus.gain, // giữ focus cho nhạc nền
          stayAwake: true,
        ),
      ),
    );
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.play(
      AssetSource("audio/sound/bgAudio.mp3"),
      volume: _isMuted ? 0 : 1,
    );

    // --- SFX preload ---
    await FlameAudio.audioCache.loadAll([
      'sound/click.mp3',
      'sound/countdown.mp3',
      'sound/win.mp3',
      'sound/youlose.mp3',
    ]);
  }

  void toggleMute() {
    _isMuted = !_isMuted;
    _bgmPlayer.setVolume(_isMuted ? 0 : 1);
    notifyListeners();
  }

  // --- Private helper ---
  Future<void> _playSfx(String file) async {
    try {
      await FlameAudio.play(file, volume: _isMuted ? 0 : 1);
    } catch (e) {
      debugPrint("Error playing SFX: $e");
    }
  }

  // --- Public SFX methods ---
  Future<void> playClick() => _playSfx('sound/click.mp3');
  Future<void> playCountdown() => _playSfx('sound/countdown.mp3');
  Future<void> playWin() => _playSfx('sound/win.mp3');
  Future<void> playLose() => _playSfx('sound/youlose.mp3');

  @override
  void dispose() {
    _bgmPlayer.dispose();
    super.dispose();
  }
}
