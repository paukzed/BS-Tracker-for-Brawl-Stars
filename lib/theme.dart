import 'package:flutter/material.dart';

class C {
  static const bg = Color(0xFF000000);
  static const card = Color(0xFF111111);
  static const cardBorder = Color(0xFF333333);
  static const gold = Color(0xFFFFD700);
  static const white = Colors.white;
  static const grey = Color(0xFF888888);
  static const darkGrey = Color(0xFF222222);

  // Prime trophy colour — used for brawlers with ≥ 1000 trophies.
  static const prime = Color(0xFF00FFFF);
}

/// Returns the trophy colour for a given trophy count.
/// ≥ 1000 → Prime (cyan), otherwise → gold.
Color trophyColor(int trophies) =>
    trophies >= 1000 ? C.prime : C.gold;

