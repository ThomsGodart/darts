import 'package:flutter/material.dart';

import '../session/session.dart';

/// The icon of each game on the game grid of the setup.
IconData gameIcon(GameKind kind) => switch (kind) {
  GameKind.x01 => Icons.gps_fixed,
  GameKind.cricket => Icons.sports_cricket,
  GameKind.shanghai => Icons.location_city,
  GameKind.killer => Icons.local_fire_department,
  GameKind.halveIt => Icons.call_split,
  GameKind.golf => Icons.golf_course,
  GameKind.aroundTheClock => Icons.schedule,
  GameKind.bobs27 => Icons.numbers,
  GameKind.countUp => Icons.trending_up,
  GameKind.baseball => Icons.sports_baseball,
  GameKind.hitAndBeat => Icons.bolt,
  GameKind.powersOfTwo => Icons.superscript,
  GameKind.beerTap => Icons.sports_bar,
  GameKind.combat => Icons.shield_outlined,
  GameKind.radar => Icons.radar,
  GameKind.minigolf => Icons.flag_outlined,
  GameKind.football => Icons.sports_soccer,
  GameKind.warlord => Icons.military_tech,
  GameKind.horses => Icons.pets,
};
