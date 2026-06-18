// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';
import '../utils/constants.dart';
import '../utils/preferences.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final best = Preferences.instance.getBestStreak();
    final games = Preferences.instance.getGamesPlayed();

    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _AuraPainter(_ctrl.value),
          ),
        ),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 2),
            // four crystals cycling
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) {
                final lit = (_ctrl.value * 4).floor() % 4;
                return SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(children: [
                    _crystalDot(lit, 0, const Offset(0.5, 0)),
                    _crystalDot(lit, 1, const Offset(1, 0.5)),
                    _crystalDot(lit, 2, const Offset(0.5, 1)),
                    _crystalDot(lit, 3, const Offset(0, 0.5)),
                  ]),
                );
              },
            ),
            const SizedBox(height: 22),
            Text('MIRRORMIMIC',
                style: techno(34,
                    color: kAccent, weight: FontWeight.w900, letterSpacing: 6)),
            const SizedBox(height: 8),
            Text('WATCH  ·  REMEMBER  ·  REPEAT',
                style: techno(11, color: kTextDim, letterSpacing: 4)),
            const SizedBox(height: 28),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _chip(Icons.local_fire_department_rounded, 'BEST  $best',
                  kAccent),
              const SizedBox(width: 14),
              _chip(Icons.sports_esports_rounded, '$games PLAYED', kTextDim),
            ]),
            const Spacer(flex: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(children: [
                _btn('PLAY', Icons.play_arrow_rounded, true, () {
                  context.read<GameState>().startGame();
                  Navigator.of(context)
                      .push(MaterialPageRoute(
                          builder: (_) => const GameScreen()))
                      .then((_) => setState(() {}));
                }),
                const SizedBox(height: 14),
                _btn('SETTINGS', Icons.tune_rounded, false, () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen()));
                }),
              ]),
            ),
            const SizedBox(height: 56),
          ]),
        ),
      ]),
    );
  }

  Widget _crystalDot(int lit, int idx, Offset pos) {
    final cr = kCrystals[idx];
    final on = lit == idx;
    return Align(
      alignment: Alignment(pos.dx * 2 - 1, pos.dy * 2 - 1),
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? cr.lit : cr.base,
          boxShadow: on
              ? [BoxShadow(color: cr.lit.withOpacity(0.7), blurRadius: 24)]
              : null,
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(label, style: techno(12)),
        ]),
      );

  Widget _btn(String label, IconData icon, bool primary, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(
                    colors: [Color(0xFF7A4DD6), Color(0xFFA274F2)])
                : null,
            color: primary ? null : kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: primary ? kAccent.withOpacity(0.7) : kBorder,
                width: primary ? 1.5 : 1),
            boxShadow: primary
                ? [BoxShadow(color: kAccent.withOpacity(0.3), blurRadius: 22)]
                : null,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(label,
                style: techno(15,
                    color: primary ? Colors.white : kTextDim,
                    letterSpacing: 3)),
          ]),
        ),
      );
}

class _AuraPainter extends CustomPainter {
  final double t;
  _AuraPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.32);
    for (int k = 0; k < 3; k++) {
      final phase = ((t + k / 3) % 1.0);
      canvas.drawCircle(
          center,
          phase * size.width * 0.6,
          Paint()
            ..color = kAccent.withOpacity(0.10 * (1 - phase))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_AuraPainter o) => o.t != t;
}
