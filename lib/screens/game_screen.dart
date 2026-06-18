// lib/screens/game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';
import '../utils/constants.dart';
import '../utils/preferences.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Consumer<GameState>(builder: (ctx, st, _) {
        return Stack(children: [
          SafeArea(
            child: Column(children: [
              _header(context, st),
              const Spacer(),
              _statusText(st),
              const SizedBox(height: 24),
              _crystalPad(st),
              const Spacer(),
              _footer(st),
              const SizedBox(height: 24),
            ]),
          ),
          if (st.phase == Phase.gameOver) _gameOver(context, st),
        ]);
      }),
    );
  }

  Widget _header(BuildContext context, GameState st) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kBorder)),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: kTextDim, size: 16),
            ),
          ),
          const Spacer(),
          Column(children: [
            Text('STREAK ${st.streak}',
                style: techno(18, color: kAccent, weight: FontWeight.w900)),
            Text('BEST ${st.best}',
                style: techno(9, color: kTextDim, letterSpacing: 2)),
          ]),
          const Spacer(),
          const SizedBox(width: 36),
        ]),
      );

  Widget _statusText(GameState st) {
    String label;
    Color color;
    switch (st.phase) {
      case Phase.watching:
        label = 'WATCH CLOSELY...';
        color = kTextDim;
        break;
      case Phase.repeating:
        label = 'YOUR TURN — REPEAT IT';
        color = kAccent;
        break;
      case Phase.gameOver:
        label = 'SEQUENCE BROKEN';
        color = const Color(0xFFFF4D8D);
        break;
      default:
        label = 'GET READY';
        color = kTextDim;
    }
    return Column(children: [
      Text(label, style: techno(13, color: color, letterSpacing: 3)),
      const SizedBox(height: 6),
      Text('LENGTH ${st.sequence.length}',
          style: techno(10, color: kTextDim, letterSpacing: 2)),
    ]);
  }

  Widget _crystalPad(GameState st) {
    return LayoutBuilder(builder: (context, _) {
      final w = MediaQuery.of(context).size.width;
      final pad = (w - 60).clamp(0.0, 360.0);
      return SizedBox(
        width: pad,
        height: pad,
        child: Stack(children: [
          _crystal(st, 0, const Alignment(0, -1), pad), // top
          _crystal(st, 1, const Alignment(1, 0), pad),  // right
          _crystal(st, 2, const Alignment(0, 1), pad),  // bottom
          _crystal(st, 3, const Alignment(-1, 0), pad), // left
          // center hub
          Align(
            alignment: Alignment.center,
            child: Container(
              width: pad * 0.26,
              height: pad * 0.26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kSurface,
                border: Border.all(color: kBorder, width: 2),
              ),
              child: Center(
                child: Text('${st.streak}',
                    style: techno(pad * 0.10,
                        color: kAccent, weight: FontWeight.w900)),
              ),
            ),
          ),
        ]),
      );
    });
  }

  Widget _crystal(GameState st, int idx, Alignment align, double pad) {
    final cr = kCrystals[idx];
    final lit = st.litCrystal == idx;
    final wrong = st.wrongCrystal == idx && st.phase == Phase.gameOver;
    final sizeC = pad * 0.40;
    final color = wrong
        ? const Color(0xFFFF3B3B)
        : (lit ? cr.lit : cr.base);
    return Align(
      alignment: align,
      child: GestureDetector(
        onTap: () {
          if (st.phase == Phase.repeating) {
            if (Preferences.instance.isVibrationEnabled()) {
              HapticFeedback.lightImpact();
            }
            st.tapCrystal(idx);
          }
        },
        child: Container(
          width: sizeC,
          height: sizeC,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.3),
              colors: [
                Color.lerp(color, Colors.white, lit ? 0.4 : 0.08)!,
                color,
              ],
            ),
            border: Border.all(
                color: lit ? Colors.white.withOpacity(0.8) : kBorder,
                width: lit ? 3 : 1.5),
            boxShadow: lit
                ? [BoxShadow(color: cr.lit.withOpacity(0.7), blurRadius: 30)]
                : null,
          ),
        ),
      ),
    );
  }

  Widget _footer(GameState st) {
    if (st.phase == Phase.repeating) {
      return GestureDetector(
        onTap: () => st.replaySequence(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kBorder),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.replay_rounded, color: kTextDim, size: 16),
            const SizedBox(width: 6),
            Text('REPLAY PATTERN',
                style: techno(10, color: kTextDim, letterSpacing: 2)),
          ]),
        ),
      );
    }
    return const SizedBox(height: 40);
  }

  Widget _gameOver(BuildContext context, GameState st) => Container(
        color: Colors.black.withOpacity(0.82),
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 36),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: kSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kAccent.withOpacity(0.5), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: kAccent.withOpacity(0.2),
                    blurRadius: 40,
                    spreadRadius: 4)
              ],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(
                  st.isNewBest
                      ? Icons.emoji_events_rounded
                      : Icons.psychology_alt_rounded,
                  color: st.isNewBest ? kStarOn : kAccent,
                  size: 44),
              const SizedBox(height: 14),
              Text(st.isNewBest ? 'NEW BEST STREAK!' : 'SEQUENCE BROKEN',
                  style: techno(16,
                      color: st.isNewBest ? kStarOn : kAccent,
                      weight: FontWeight.w900,
                      letterSpacing: 2)),
              const SizedBox(height: 10),
              Text('YOU REACHED A STREAK OF',
                  style: techno(9, color: kTextDim, letterSpacing: 2)),
              const SizedBox(height: 4),
              Text('${st.streak}',
                  style: techno(48,
                      color: kTextPrimary, weight: FontWeight.w900)),
              Text('BEST  ${st.best}',
                  style: techno(11, color: kTextDim, letterSpacing: 2)),
              const SizedBox(height: 22),
              Row(mainAxisSize: MainAxisSize.min, children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 12),
                    decoration: BoxDecoration(
                      color: kBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kBorder),
                    ),
                    child: Text('HOME',
                        style: techno(12, color: kTextDim, letterSpacing: 2)),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => st.startGame(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF7A4DD6), Color(0xFFA274F2)]),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('PLAY AGAIN',
                        style: techno(12, letterSpacing: 2)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      );
}
