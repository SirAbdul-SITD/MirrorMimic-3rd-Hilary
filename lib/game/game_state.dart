// lib/game/game_state.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/preferences.dart';
import '../utils/audio_manager.dart';

enum Phase { idle, watching, repeating, gameOver }

class GameState extends ChangeNotifier {
  final _rng = Random();
  final List<int> sequence = [];
  int inputIndex = 0;
  Phase phase = Phase.idle;
  int litCrystal = -1; // currently glowing crystal (-1 none)
  int streak = 0; // completed rounds
  int best = 0;
  bool initialized = false;
  int? wrongCrystal; // flashes red on mistake

  // difficulty: playback speeds up slightly as the sequence grows
  Duration get _onDur => Duration(
      milliseconds: (560 - (sequence.length * 12)).clamp(260, 560));
  Duration get _gapDur => Duration(
      milliseconds: (260 - (sequence.length * 6)).clamp(120, 260));

  void init() {
    best = Preferences.instance.getBestStreak();
    initialized = true;
    phase = Phase.idle;
    notifyListeners();
  }

  void startGame() {
    sequence.clear();
    streak = 0;
    wrongCrystal = null;
    Preferences.instance.incrementGamesPlayed();
    _nextRound();
  }

  void _nextRound() {
    sequence.add(_rng.nextInt(4));
    inputIndex = 0;
    _playSequence();
  }

  Future<void> _playSequence() async {
    phase = Phase.watching;
    litCrystal = -1;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 500));
    for (final c in sequence) {
      litCrystal = c;
      AudioManager.instance.playTone(c);
      notifyListeners();
      await Future.delayed(_onDur);
      litCrystal = -1;
      notifyListeners();
      await Future.delayed(_gapDur);
    }
    phase = Phase.repeating;
    notifyListeners();
  }

  /// Player taps a crystal during the repeating phase.
  Future<void> tapCrystal(int c) async {
    if (phase != Phase.repeating) return;
    AudioManager.instance.playTone(c);
    litCrystal = c;
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 180), () {
      if (litCrystal == c) {
        litCrystal = -1;
        notifyListeners();
      }
    });

    if (c == sequence[inputIndex]) {
      inputIndex++;
      if (inputIndex == sequence.length) {
        // round cleared
        streak++;
        Preferences.instance.saveBestStreak(streak);
        if (streak > best) best = streak;
        AudioManager.instance.playLevel();
        phase = Phase.watching;
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 650));
        _nextRound();
      }
    } else {
      // mistake
      wrongCrystal = c;
      phase = Phase.gameOver;
      AudioManager.instance.playWrong();
      Preferences.instance.saveBestStreak(streak);
      notifyListeners();
    }
  }

  void replaySequence() {
    if (phase == Phase.repeating) _playSequence();
  }

  bool get isNewBest =>
      phase == Phase.gameOver && streak > 0 && streak >= best;

  void reset() {
    phase = Phase.idle;
    sequence.clear();
    streak = 0;
    litCrystal = -1;
    wrongCrystal = null;
    notifyListeners();
  }
}
