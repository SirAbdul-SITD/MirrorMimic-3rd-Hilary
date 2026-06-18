// lib/utils/audio_manager.dart
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'preferences.dart';

class AudioManager {
  static final AudioManager instance = AudioManager._();
  AudioManager._();

  final List<AudioPlayer> _tones =
      List.generate(4, (_) => AudioPlayer());
  final _wrong = AudioPlayer();
  final _level = AudioPlayer();
  final _music = AudioPlayer();
  bool _ready = false;

  Future<void> init() async {
    try {
      for (int i = 0; i < 4; i++) {
        await _tones[i].setSource(AssetSource('sounds/tone${i + 1}.wav'));
      }
      await _wrong.setSource(AssetSource('sounds/wrong.wav'));
      await _level.setSource(AssetSource('sounds/level.wav'));
      _ready = true;
    } catch (_) {}
    startMusic();
  }

  bool get _soundOn => Preferences.instance.isSoundEnabled();
  bool get _musicOn => Preferences.instance.isMusicEnabled();

  Future<void> startMusic() async {
    if (!_musicOn) return;
    try {
      final track = 1 + Random().nextInt(3);
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.28);
      await _music.play(AssetSource('music/ambient_$track.wav'));
    } catch (_) {}
  }

  Future<void> stopMusic() async => _music.stop();

  Future<void> _play(AudioPlayer p) async {
    if (!_ready || !_soundOn) return;
    await p.stop();
    await p.resume();
  }

  Future<void> playTone(int i) => _play(_tones[i % 4]);
  Future<void> playWrong() => _play(_wrong);
  Future<void> playLevel() => _play(_level);
}
