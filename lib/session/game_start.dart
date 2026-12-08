import 'dart:math';

import 'game_config.dart';
import 'player.dart';

/// Why a game cannot start.
enum StartProblem {
  /// Nobody is to play.
  noPlayers,

  /// More sides than a game takes.
  tooManyPlayers,

  /// Fewer sides than the rules ask for.
  tooFewPlayers,

  /// Someone holds two of the scores.
  samePlayerTwice,

  /// The rules themselves cannot be played.
  invalidRules,

  /// A virtual opponent, alone or in a team, in a game entered dart by
  /// dart: nobody would throw for it.
  botCannotPlay,
}

/// What keeps [sides], in throwing order, from starting a game with
/// [config]; null when nothing does. The one place that says so: the
/// session refuses what this refuses, and the setup asks before offering
/// to start.
StartProblem? startProblem(List<Player> sides, GameConfig config) {
  if (sides.isEmpty) return StartProblem.noPlayers;
  if (sides.length > config.maxSides) return StartProblem.tooManyPlayers;
  if (sides.length < config.minPlayers) return StartProblem.tooFewPlayers;
  if (sides.map((side) => side.id).toSet().length != sides.length) {
    return StartProblem.samePlayerTwice;
  }
  if (!config.isValid) return StartProblem.invalidRules;
  final throwers = sides.expand((side) => side.throwers);
  if (!config.takesTotals && throwers.any((thrower) => thrower.isBot)) {
    return StartProblem.botCannotPlay;
  }
  return null;
}

/// A game picked at random for [sides], with random rules among those the
/// setup offers: one [sides] can play, as a single game (an X01 is one
/// leg). Only the [kinds] are drawn from, all of them by default. Throws
/// [StateError] when [sides] can play none of them.
GameConfig randomGameConfig(
  Random random,
  List<Player> sides, {
  Iterable<GameKind> kinds = GameKind.values,
}) {
  T pick<T>(List<T> options) => options[random.nextInt(options.length)];
  GameConfig rulesOf(GameKind kind) => switch (kind) {
    GameKind.x01 => X01Config(
      startScore: pick(X01Config.offeredStartScores),
      outRule: pick(OutRule.values),
    ),
    GameKind.cricket => CricketConfig(variant: pick(CricketVariant.values)),
    GameKind.shanghai => ShanghaiConfig(
      length: pick(ShanghaiLength.values),
      instantShanghai: random.nextBool(),
    ),
    GameKind.killer => KillerConfig(
      lives: pick(KillerConfig.livesOptions),
      doublesToKiller: pick(KillerConfig.doublesToKillerOptions),
    ),
    GameKind.golf => GolfConfig(holes: pick(GolfConfig.holesOptions)),
    GameKind.aroundTheClock => AroundTheClockConfig(
      finishOnBull: random.nextBool(),
    ),
    GameKind.countUp => CountUpConfig(
      rounds: pick(CountUpConfig.roundsOptions),
    ),
    GameKind.hitAndBeat => HitAndBeatConfig(
      lives: pick(HitAndBeatConfig.livesOptions),
    ),
    GameKind.powersOfTwo => PowersOfTwoConfig(
      start: pick(PowersOfTwoConfig.startOptions),
    ),
    GameKind.beerTap => BeerTapConfig(
      rounds: pick(BeerTapConfig.roundsOptions),
    ),
    GameKind.combat => CombatConfig(lives: pick(CombatConfig.livesOptions)),
    GameKind.radar => RadarConfig(rounds: pick(RadarConfig.roundsOptions)),
    GameKind.minigolf => MinigolfConfig(
      holes: pick(MinigolfConfig.holesOptions),
    ),
    GameKind.football => FootballConfig(
      rounds: pick(FootballConfig.roundsOptions),
    ),
    GameKind.warlord => WarlordConfig(
      rounds: pick(WarlordConfig.roundsOptions),
    ),
    GameKind.horses => HorsesConfig(pieces: pick(HorsesConfig.piecesOptions)),
    GameKind.halveIt ||
    GameKind.bobs27 ||
    GameKind.baseball => defaultConfigOf(kind),
  };
  final playable = [
    for (final kind in kinds)
      if (startProblem(sides, rulesOf(kind)) == null) kind,
  ];
  if (playable.isEmpty) throw StateError('No game these sides can play');
  return rulesOf(pick(playable));
}
