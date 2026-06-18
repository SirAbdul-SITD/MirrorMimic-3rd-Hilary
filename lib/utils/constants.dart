// lib/utils/constants.dart
import 'package:flutter/material.dart';

// ── MirrorMimic palette: obsidian shrine + four elemental crystals ──────
const Color kBg          = Color(0xFF0B0A12);
const Color kSurface     = Color(0xFF16141F);
const Color kBorder      = Color(0xFF2C2838);
const Color kAccent      = Color(0xFFB58CFF);
const Color kTextPrimary = Color(0xFFF1ECFA);
const Color kTextDim     = Color(0xFF8A839E);

/// Four crystals: base (dim) and lit (bright) colors.
class Crystal {
  final Color base;
  final Color lit;
  final String name;
  const Crystal(this.base, this.lit, this.name);
}

const List<Crystal> kCrystals = [
  Crystal(Color(0xFF15414A), Color(0xFF35E0D6), 'AQUA'),   // teal
  Crystal(Color(0xFF4A1530), Color(0xFFFF4D8D), 'RUBY'),   // pink
  Crystal(Color(0xFF153A4A), Color(0xFF3DA6FF), 'AZURE'),  // blue
  Crystal(Color(0xFF433A12), Color(0xFFFFD23D), 'AMBER'),  // gold
];

const Color kStarOn  = Color(0xFFFFD54F);
const Color kStarOff = Color(0xFF262234);

TextStyle techno(double size,
        {Color color = kTextPrimary,
        FontWeight weight = FontWeight.bold,
        double letterSpacing = 1.5}) =>
    TextStyle(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing);
