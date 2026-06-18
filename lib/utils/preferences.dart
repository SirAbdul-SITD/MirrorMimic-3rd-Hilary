// lib/utils/preferences.dart
import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  static final Preferences instance = Preferences._();
  Preferences._();

  SharedPreferences? _p;
  Future<void> init() async => _p = await SharedPreferences.getInstance();

  int getBestStreak() => _p?.getInt('best_streak') ?? 0;
  int getGamesPlayed() => _p?.getInt('games_played') ?? 0;
  bool isSoundEnabled() => _p?.getBool('sound') ?? true;
  bool isMusicEnabled() => _p?.getBool('music') ?? true;
  bool isVibrationEnabled() => _p?.getBool('vibration') ?? true;

  Future<void> saveBestStreak(int s) async {
    if (s > getBestStreak()) await _p?.setInt('best_streak', s);
  }

  Future<void> incrementGamesPlayed() async =>
      _p?.setInt('games_played', getGamesPlayed() + 1);

  Future<void> setSoundEnabled(bool v) async => _p?.setBool('sound', v);
  Future<void> setMusicEnabled(bool v) async => _p?.setBool('music', v);
  Future<void> setVibrationEnabled(bool v) async => _p?.setBool('vibration', v);
}
