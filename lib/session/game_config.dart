import 'dart:math';

import 'dart.dart';
import 'player.dart';

/// The highest number on the board.
const lastSector = 20;

/// Most players a game can have.
const maxPlayers = 8;

/// Darts thrown in a full visit.
const dartsPerVisit = 3;

/// Every score a single dart can make: singles, doubles, trebles, 25, bull.
final Set<int> singleDartScores = {
  for (var n = 1; n <= 20; n++) ...[n, 2 * n, 3 * n],
  25,
  50,
};

final Set<int> _doubles = {for (var n = 1; n <= 20; n++) 2 * n, 50};

final Set<int> _doublesAndTrebles = {
  ..._doubles,
  for (var n = 1; n <= 20; n++) 3 * n,
};

/// How a player is allowed to finish a leg.
enum OutRule {
  /// Any dart that brings the remaining score to exactly 0 wins.
  straight,

  /// The finishing dart must be a double (the bull counts as one).
  double,

  /// The finishing dart must be a double or a treble.
  master;

  /// Scores the finishing dart may make.
  Set<int> get finishingDartScores => switch (this) {
    straight => singleDartScores,
    double => _doubles,
    master => _doublesAndTrebles,
  };

  /// Whether [dart] may be the one that brings the remaining score to 0.
  bool allowsFinishOn(Dart dart) => switch (this) {
    straight => dart != Dart.miss,
    double => dart.isDouble,
    master => dart.isDouble || dart.multiplier == 3,
  };

  /// Whether a visit leaving [remaining] busts, whatever the last dart.
  bool bustsOn(int remaining) =>
      remaining < 0 || (remaining == 1 && !finishingDartScores.contains(1));
}

/// The games that can be played. Their names are stored with every game
/// started: never rename one.
enum GameKind {
  x01,
  cricket,
  shanghai,
  killer,
  halveIt,
  golf,
  aroundTheClock,
  bobs27,
  countUp,
  baseball,
  hitAndBeat,
  powersOfTwo,
  beerTap,
  combat,
  radar,
  minigolf,
  football,
  warlord,
  horses,
}

/// Rules of a game, recorded with it so replays stay exact. Its type says
/// which game is played.
sealed class GameConfig {
  const GameConfig();

  GameKind get kind;

  /// Whether a game can be played with these rules.
  bool get isValid;

  /// Fewest players these rules can be played with.
  int get minPlayers => 1;

  /// Whether a visit can be entered as its total, without its darts: what
  /// a virtual opponent needs to play.
  bool get takesTotals => false;

  /// The most sides the game takes.
  int get maxSides => maxPlayers;

  /// These rules with what they leave to chance drawn from [random], as
  /// the game starting with them will be played and stored.
  GameConfig drawn(Random random) => this;

  /// These rules with their draw left to the next game: a rematch plays
  /// the same rules, not the same luck.
  GameConfig get undrawn => this;
}

/// Rules of an X01 game: one leg, and the match it may be a leg of.
final class X01Config extends GameConfig {
  const X01Config({
    this.startScore = 501,
    this.outRule = OutRule.double,
    this.doubleIn = false,
    this.trackDoubles = false,
    this.legsToWin = 1,
    this.setsToWin = 1,
  });

  /// Start scores the setup offers; any score above 1 can be played.
  static const offeredStartScores = [170, 301, 501, 701];

  /// Legs to win the setup offers: a single leg, or first to 2, 3 or 5.
  static const offeredLegsToWin = [1, 2, 3, 5];

  /// Sets to win the setup offers.
  static const offeredSetsToWin = [1, 2, 3];

  final int startScore;
  final OutRule outRule;

  /// Whether a player scores nothing until they hit a double.
  final bool doubleIn;

  /// Whether a visit entered as a total is asked how many of its darts
  /// were thrown at a finish, for the checkout rate. Visits entered dart
  /// by dart are counted either way. Not a rule: it changes no score.
  final bool trackDoubles;

  /// Legs a player must win to take a set (the match, without sets).
  final int legsToWin;

  /// Sets a player must win to take the match.
  final int setsToWin;

  /// Whether legs are chained into a match, rather than played alone.
  bool get isMatch => legsToWin > 1 || setsToWin > 1;

  X01Config copyWith({
    int? startScore,
    OutRule? outRule,
    bool? doubleIn,
    bool? trackDoubles,
    int? legsToWin,
    int? setsToWin,
  }) => X01Config(
    startScore: startScore ?? this.startScore,
    outRule: outRule ?? this.outRule,
    doubleIn: doubleIn ?? this.doubleIn,
    trackDoubles: trackDoubles ?? this.trackDoubles,
    legsToWin: legsToWin ?? this.legsToWin,
    setsToWin: setsToWin ?? this.setsToWin,
  );

  @override
  GameKind get kind => GameKind.x01;

  @override
  bool get isValid => startScore > 1 && legsToWin >= 1 && setsToWin >= 1;

  @override
  bool get takesTotals => true;

  @override
  bool operator ==(Object other) =>
      other is X01Config &&
      other.startScore == startScore &&
      other.outRule == outRule &&
      other.doubleIn == doubleIn &&
      other.trackDoubles == trackDoubles &&
      other.legsToWin == legsToWin &&
      other.setsToWin == setsToWin;

  @override
  int get hashCode => Object.hash(
    startScore,
    outRule,
    doubleIn,
    trackDoubles,
    legsToWin,
    setsToWin,
  );
}

/// Numbers that count in cricket, as a board lists them; 25 is the bull.
const cricketNumbers = [20, 19, 18, 17, 16, 15, Dart.bullSector];

/// Marks a number needs to be closed.
const marksToClose = 3;

/// How the marks past a closed number are scored.
enum CricketVariant {
  /// They score for the thrower; the most points wins.
  standard,

  /// They score for every opponent still open; the fewest points wins.
  cutThroat;

  /// Whether extra marks score for the thrower, or against the others.
  bool get scoresForThrower => this == standard;

  /// Whether a player who closed everything on [points] wins against
  /// everyone's [allPoints] (theirs included): ties win.
  bool wins(int points, Iterable<int> allPoints) => switch (this) {
    standard => allPoints.every((p) => p <= points),
    cutThroat => allPoints.every((p) => p >= points),
  };
}

/// Where the darts of a cricket game are entered.
enum CricketInput {
  /// On the board itself: single, double and treble next to each number.
  board,

  /// On the dart keypad under the board.
  keypad,
}

/// Rules of a cricket game, and how the players chose to enter it.
final class CricketConfig extends GameConfig {
  const CricketConfig({
    this.variant = CricketVariant.standard,
    this.input = CricketInput.board,
  });

  final CricketVariant variant;
  final CricketInput input;

  @override
  GameKind get kind => GameKind.cricket;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) =>
      other is CricketConfig &&
      other.variant == variant &&
      other.input == input;

  @override
  int get hashCode => Object.hash(variant, input);
}

/// How long a Shanghai game runs.
enum ShanghaiLength {
  /// Numbers 1 through 7.
  oneToSeven,

  /// Numbers 14 through 20.
  fourteenToTwenty,

  /// Numbers 1 through 20.
  oneToTwenty;

  /// Numbers in order for this length.
  List<int> get numbers => switch (this) {
    oneToSeven => const [1, 2, 3, 4, 5, 6, 7],
    fourteenToTwenty => const [14, 15, 16, 17, 18, 19, 20],
    oneToTwenty => const [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
      11,
      12,
      13,
      14,
      15,
      16,
      17,
      18,
      19,
      20,
    ],
  };
}

/// Rules of a Shanghai game.
final class ShanghaiConfig extends GameConfig {
  const ShanghaiConfig({
    this.length = ShanghaiLength.oneToSeven,
    this.instantShanghai = true,
  });

  final ShanghaiLength length;

  /// Whether S+D+T of the number in one visit wins at once.
  final bool instantShanghai;

  @override
  GameKind get kind => GameKind.shanghai;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) =>
      other is ShanghaiConfig &&
      other.length == length &&
      other.instantShanghai == instantShanghai;

  @override
  int get hashCode => Object.hash(length, instantShanghai);
}

/// Fewest players for Killer.
const minKillerPlayers = 3;

/// Rules of a Killer game.
final class KillerConfig extends GameConfig {
  const KillerConfig({this.lives = 3, this.doublesToKiller = 1});

  static const livesOptions = [3, 5];
  static const doublesToKillerOptions = [1, 3];

  /// Lives each player starts with, one of [livesOptions].
  final int lives;

  /// Own doubles needed to become Killer, one of [doublesToKillerOptions].
  final int doublesToKiller;

  @override
  GameKind get kind => GameKind.killer;

  @override
  bool get isValid =>
      livesOptions.contains(lives) &&
      doublesToKillerOptions.contains(doublesToKiller);

  @override
  int get minPlayers => minKillerPlayers;

  @override
  bool operator ==(Object other) =>
      other is KillerConfig &&
      other.lives == lives &&
      other.doublesToKiller == doublesToKiller;

  @override
  int get hashCode => Object.hash(lives, doublesToKiller);
}

/// What a Halve-It round is thrown at: a number in any ring, or one ring
/// of it only.
class HalveItTarget {
  const HalveItTarget(this.sector, {this.multiplier});

  final int sector;

  /// The only ring that counts; null when the whole number does.
  final int? multiplier;

  /// What [dart] scores on this target; 0 when it lands elsewhere.
  int scoreOf(Dart dart) =>
      dart.sector == sector &&
          (multiplier == null || dart.multiplier == multiplier)
      ? dart.score
      : 0;

  /// "20", "D7", "T10", "Bull".
  String get label => switch ((sector, multiplier)) {
    (Dart.bullSector, _) => 'Bull',
    (_, 2) => 'D$sector',
    (_, 3) => 'T$sector',
    _ => '$sector',
  };
}

/// The rounds of a Halve-It game, in order.
const halveItTargets = [
  HalveItTarget(20),
  HalveItTarget(16),
  HalveItTarget(7, multiplier: 2),
  HalveItTarget(14),
  HalveItTarget(10, multiplier: 3),
  HalveItTarget(17),
  HalveItTarget(Dart.bullSector),
];

/// What every Halve-It player starts on: nothing. The first target sets
/// the score the misses then halve.
const halveItStartScore = 0;

/// Rules of a Halve-It game: there is nothing to choose.
final class HalveItConfig extends GameConfig {
  const HalveItConfig();

  @override
  GameKind get kind => GameKind.halveIt;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) => other is HalveItConfig;

  @override
  int get hashCode => (HalveItConfig).hashCode;
}

/// Strokes a missed hole costs in Golf.
const golfMissStrokes = 5;

/// Strokes the [last] dart of a visit costs on [hole]: a double is a hole
/// in one, a treble 3, a single 4; anything else, or no dart at all, a
/// miss.
int golfStrokes(Dart? last, {required int hole}) {
  if (last == null || last.sector != hole) return golfMissStrokes;
  return switch (last.multiplier) {
    2 => 1,
    3 => 3,
    1 => 4,
    _ => golfMissStrokes,
  };
}

/// Rules of a Golf game.
final class GolfConfig extends GameConfig {
  const GolfConfig({this.holes = 9});

  static const holesOptions = [9, 18];

  /// Holes played, one of [holesOptions]: hole n is the number n.
  final int holes;

  @override
  GameKind get kind => GameKind.golf;

  @override
  bool get isValid => holesOptions.contains(holes);

  @override
  bool operator ==(Object other) => other is GolfConfig && other.holes == holes;

  @override
  int get hashCode => holes.hashCode;
}

/// Rules of an Around the Clock game.
final class AroundTheClockConfig extends GameConfig {
  const AroundTheClockConfig({this.finishOnBull = true});

  /// Whether the bull comes after 20, as the last target.
  final bool finishOnBull;

  /// Targets to hit to win: 1 to 20, then the bull if asked.
  int get targets => finishOnBull ? lastSector + 1 : lastSector;

  @override
  GameKind get kind => GameKind.aroundTheClock;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) =>
      other is AroundTheClockConfig && other.finishOnBull == finishOnBull;

  @override
  int get hashCode => finishOnBull.hashCode;
}

/// What every Bob's 27 player starts on.
const bobs27StartScore = 27;

/// The targets of Bob's 27, in order: double 1 to double 20, then the bull.
final List<Dart> bobs27Targets = List.unmodifiable([
  for (var n = 1; n <= 20; n++) Dart.double(n),
  Dart.bull,
]);

/// Rules of a Bob's 27 game: there is nothing to choose.
final class Bobs27Config extends GameConfig {
  const Bobs27Config();

  @override
  GameKind get kind => GameKind.bobs27;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) => other is Bobs27Config;

  @override
  int get hashCode => (Bobs27Config).hashCode;
}

/// Rules of a Count-Up game.
final class CountUpConfig extends GameConfig {
  const CountUpConfig({this.rounds = 8});

  static const roundsOptions = [8, 10];

  /// Visits each player throws, one of [roundsOptions].
  final int rounds;

  @override
  GameKind get kind => GameKind.countUp;

  @override
  bool get isValid => roundsOptions.contains(rounds);

  @override
  bool get takesTotals => true;

  @override
  bool operator ==(Object other) =>
      other is CountUpConfig && other.rounds == rounds;

  @override
  int get hashCode => rounds.hashCode;
}

/// Innings of a Baseball game before any extra one.
const baseballInnings = 9;

/// The last inning that can be played, extra ones included: the board
/// has no number past it.
const baseballLastInning = lastSector;

/// Rules of a Baseball game: there is nothing to choose.
final class BaseballConfig extends GameConfig {
  const BaseballConfig();

  @override
  GameKind get kind => GameKind.baseball;

  @override
  bool get isValid => true;

  @override
  bool operator ==(Object other) => other is BaseballConfig;

  @override
  int get hashCode => (BaseballConfig).hashCode;
}

/// The rules a game of [kind] is offered with.
GameConfig defaultConfigOf(GameKind kind) => switch (kind) {
  GameKind.x01 => const X01Config(),
  GameKind.cricket => const CricketConfig(),
  GameKind.shanghai => const ShanghaiConfig(),
  GameKind.killer => const KillerConfig(),
  GameKind.halveIt => const HalveItConfig(),
  GameKind.golf => const GolfConfig(),
  GameKind.aroundTheClock => const AroundTheClockConfig(),
  GameKind.bobs27 => const Bobs27Config(),
  GameKind.countUp => const CountUpConfig(),
  GameKind.baseball => const BaseballConfig(),
  GameKind.hitAndBeat => const HitAndBeatConfig(),
  GameKind.powersOfTwo => const PowersOfTwoConfig(),
  GameKind.beerTap => const BeerTapConfig(),
  GameKind.combat => const CombatConfig(),
  GameKind.radar => const RadarConfig(),
  GameKind.minigolf => const MinigolfConfig(),
  GameKind.football => const FootballConfig(),
  GameKind.warlord => const WarlordConfig(),
  GameKind.horses => const HorsesConfig(),
};

/// What a game starts from: who plays, in throwing order, and the rules.
typedef GameSetup = ({List<Player> players, GameConfig config});

/// Rules of a Hit and Beat game: each visit must reach the target the one
/// before set, or cost a life.
final class HitAndBeatConfig extends GameConfig {
  const HitAndBeatConfig({this.lives = 3});

  static const livesOptions = [3, 5];

  /// Lives each player starts with, one of [livesOptions].
  final int lives;

  @override
  GameKind get kind => GameKind.hitAndBeat;

  @override
  bool get isValid => livesOptions.contains(lives);

  @override
  int get minPlayers => 2;

  @override
  bool get takesTotals => true;

  @override
  bool operator ==(Object other) =>
      other is HitAndBeatConfig && other.lives == lives;

  @override
  int get hashCode => lives.hashCode;
}

/// Rules of a Powers of Two game: count down from [start], a visit only
/// counting when its total is a power of two.
final class PowersOfTwoConfig extends GameConfig {
  const PowersOfTwoConfig({this.start = 127});

  static const startOptions = [63, 127, 255, 511];

  /// The target everyone brings down to zero, one of [startOptions].
  final int start;

  @override
  GameKind get kind => GameKind.powersOfTwo;

  @override
  bool get isValid => startOptions.contains(start);

  @override
  bool get takesTotals => true;

  @override
  bool operator ==(Object other) =>
      other is PowersOfTwoConfig && other.start == start;

  @override
  int get hashCode => start.hashCode;
}

/// What a glass of the Beer tap holds, in ml.
const beerGlass = 500;

/// Rules of a Beer tap game: each dart pours its score in ml.
final class BeerTapConfig extends GameConfig {
  const BeerTapConfig({this.rounds = 10});

  static const roundsOptions = [5, 10, 15];

  /// Visits each player throws, one of [roundsOptions].
  final int rounds;

  @override
  GameKind get kind => GameKind.beerTap;

  @override
  bool get isValid => roundsOptions.contains(rounds);

  @override
  bool operator ==(Object other) =>
      other is BeerTapConfig && other.rounds == rounds;

  @override
  int get hashCode => rounds.hashCode;
}

/// Rules of a Combat game: hit the others' numbers, heal on your own.
final class CombatConfig extends GameConfig {
  const CombatConfig({this.lives = 5});

  static const livesOptions = [5, 10];

  /// Lives each player starts with, and the most they can heal back to;
  /// one of [livesOptions].
  final int lives;

  @override
  GameKind get kind => GameKind.combat;

  @override
  bool get isValid => livesOptions.contains(lives);

  @override
  int get minPlayers => 2;

  @override
  bool operator ==(Object other) =>
      other is CombatConfig && other.lives == lives;

  @override
  int get hashCode => lives.hashCode;
}

/// Rules of a Radar game: three spots to hit each round.
final class RadarConfig extends GameConfig {
  const RadarConfig({this.rounds = 10, this.seed});

  static const roundsOptions = [5, 10, 15];

  /// Visits each player throws, one of [roundsOptions].
  final int rounds;

  /// What the spots of every round are drawn from; null until the game
  /// starts, which draws it.
  final int? seed;

  @override
  GameKind get kind => GameKind.radar;

  @override
  bool get isValid => roundsOptions.contains(rounds);

  @override
  RadarConfig drawn(Random random) => seed == null
      ? RadarConfig(rounds: rounds, seed: random.nextInt(1 << 30))
      : this;

  @override
  RadarConfig get undrawn => RadarConfig(rounds: rounds);

  @override
  bool operator ==(Object other) =>
      other is RadarConfig && other.rounds == rounds && other.seed == seed;

  @override
  int get hashCode => Object.hash(rounds, seed);
}

/// The spots of [round] (from 1) of a Radar game drawn from [seed]: a
/// single, a double and a treble, on three different numbers. The same
/// seed and round always give the same spots, on every device.
List<Dart> radarSpots(int seed, int round) {
  final next = _luck(seed, round);
  final sectors = <int>[];
  while (sectors.length < 3) {
    final sector = next(lastSector) + 1;
    if (!sectors.contains(sector)) sectors.add(sector);
  }
  return [
    Dart.single(sectors[0]),
    Dart.double(sectors[1]),
    Dart.treble(sectors[2]),
  ];
}

/// Draws from [seed] for one [key] (a round, a visit): each call gives a
/// number from 0 to its bound, excluded. The same seed and key always give
/// the same numbers, on every device.
int Function(int bound) _luck(int seed, int key) {
  // A Lehmer generator: its products stay exact in a browser's doubles,
  // unlike dart:math's Random, whose sequence is not promised to stay.
  const modulus = 2147483647;
  var state = (seed + key * 7919) % (modulus - 1) + 1;
  return (bound) {
    state = state * 48271 % modulus;
    return state % bound;
  };
}

/// The numbers of a dartboard, clockwise from the top.
const boardNumbers = [
  20, 1, 18, 4, 13, 6, 10, 15, 2, 17, //
  3, 19, 7, 16, 8, 11, 14, 9, 12, 5,
];

/// The numbers beside [sector] on the board: anticlockwise, then
/// clockwise.
(int, int) boardNeighbours(int sector) {
  final i = boardNumbers.indexOf(sector);
  return (boardNumbers[(i + 19) % 20], boardNumbers[(i + 1) % 20]);
}

/// Rules of a Minigolf game: a course of holes played by aiming.
final class MinigolfConfig extends GameConfig {
  const MinigolfConfig({this.holes = 6});

  static const holesOptions = [3, 6, 9];

  /// Holes played, one of [holesOptions], from the first of
  /// [minigolfHoles].
  final int holes;

  @override
  GameKind get kind => GameKind.minigolf;

  @override
  bool get isValid => holesOptions.contains(holes);

  @override
  bool operator ==(Object other) =>
      other is MinigolfConfig && other.holes == holes;

  @override
  int get hashCode => holes.hashCode;
}

/// Where each Minigolf hole is from the tee, in tenths of a metre: right
/// and up, as on the board.
const minigolfHoles = [
  (0, 50), (40, 40), (-60, 30), (30, -50), (-40, -40), //
  (70, 10), (-20, 70), (60, -30), (-70, -20),
];

/// Within this distance of the hole, in tenths of a metre, a ball drops.
const minigolfCup = 5;

/// Within this distance, a putt (the bull) drops the ball.
const minigolfPutt = 20;

/// Visits a player has on a hole; a ball still out after them counts
/// [minigolfMaxStrokes].
const minigolfVisitsPerHole = 3;
const minigolfMaxStrokes = 10;

/// Each number's direction, a metre long in tenths: the 20 is up, the 6
/// right, the 3 down, the 11 left.
const _directions = [
  (0, 10), (3, 10), (6, 8), (8, 6), (10, 3), (10, 0), (10, -3), (8, -6), //
  (6, -8), (3, -10), (0, -10), (-3, -10), (-6, -8), (-8, -6), (-10, -3),
  (-10, 0), (-10, 3), (-8, 6), (-6, 8), (-3, 10),
];

/// How far and which way [dart] sends the ball, in tenths of a metre: the
/// number gives the direction, the ring the length (treble 1 m, single
/// 2 m, double 3 m). Null for the bull, a putt, and for a miss.
(int, int)? minigolfShot(Dart dart) {
  if (dart.sector < 1 || dart.sector > lastSector) return null;
  final (dx, dy) = _directions[boardNumbers.indexOf(dart.sector)];
  final length = switch (dart.multiplier) {
    3 => 1,
    2 => 3,
    _ => 2,
  };
  return (dx * length, dy * length);
}

/// The number whose direction points closest to ([dx], [dy]).
int minigolfAim(int dx, int dy) {
  var best = 0;
  for (var i = 1; i < 20; i++) {
    final (x, y) = _directions[i];
    final (bx, by) = _directions[best];
    if (x * dx + y * dy > bx * dx + by * dy) best = i;
  }
  return boardNumbers[best];
}

/// Rules of a Football game: two sides push a ball toward each other's
/// goal.
final class FootballConfig extends GameConfig {
  const FootballConfig({this.rounds = 10});

  static const roundsOptions = [5, 10, 15];

  /// Visits each side throws before the final whistle, one of
  /// [roundsOptions]; a draw then plays on to the next goal.
  final int rounds;

  @override
  GameKind get kind => GameKind.football;

  @override
  bool get isValid => roundsOptions.contains(rounds);

  @override
  int get minPlayers => 2;

  @override
  int get maxSides => 2;

  @override
  bool operator ==(Object other) =>
      other is FootballConfig && other.rounds == rounds;

  @override
  int get hashCode => rounds.hashCode;
}

/// Steps from the centre spot to either goal.
const footballGoal = 6;

/// The numbers of the top half of the board, which push the ball up; the
/// bottom half pushes it down; the 6 and the 11, level with the bull, do
/// not move it.
const footballTop = {14, 9, 12, 5, 20, 1, 18, 4, 13};
const footballBottom = {10, 15, 2, 17, 3, 19, 7, 16, 8};

/// Rules of a Warlord game: numbers are territories to take from your
/// neighbours.
final class WarlordConfig extends GameConfig {
  const WarlordConfig({this.rounds = 15});

  static const roundsOptions = [10, 15, 20];

  /// Visits each player throws at most, one of [roundsOptions].
  final int rounds;

  @override
  GameKind get kind => GameKind.warlord;

  @override
  bool get isValid => roundsOptions.contains(rounds);

  @override
  int get minPlayers => 2;

  @override
  bool operator ==(Object other) =>
      other is WarlordConfig && other.rounds == rounds;

  @override
  int get hashCode => rounds.hashCode;
}

/// Numbers that win a Warlord game at once: more than half the board.
const warlordMajority = 11;

/// Rules of a Petits chevaux game: dice say which numbers move a piece.
final class HorsesConfig extends GameConfig {
  const HorsesConfig({this.pieces = 2, this.seed});

  static const piecesOptions = [2, 4];

  /// Pieces each player brings home, one of [piecesOptions].
  final int pieces;

  /// What the dice of every visit are drawn from; null until the game
  /// starts, which draws it.
  final int? seed;

  @override
  GameKind get kind => GameKind.horses;

  @override
  bool get isValid => piecesOptions.contains(pieces);

  @override
  int get minPlayers => 2;

  @override
  int get maxSides => 4;

  @override
  HorsesConfig drawn(Random random) => seed == null
      ? HorsesConfig(pieces: pieces, seed: random.nextInt(1 << 30))
      : this;

  @override
  HorsesConfig get undrawn => HorsesConfig(pieces: pieces);

  @override
  bool operator ==(Object other) =>
      other is HorsesConfig && other.pieces == pieces && other.seed == seed;

  @override
  int get hashCode => Object.hash(pieces, seed);
}

/// Squares of the Petits chevaux track, round the board.
const horsesTrack = 20;

/// Where a piece is once home: past the last square.
const horsesHome = horsesTrack + 1;

/// The two dice of visit [visit] (from 0) of a game drawn from [seed].
List<int> horsesDice(int seed, int visit) {
  final next = _luck(seed, visit);
  return [next(6) + 1, next(6) + 1];
}

/// [player] plays [die]: a 6 brings a piece out of the stable when one is
/// there; otherwise the leading piece on the track moves on, home once
/// past the last square. A piece landing where another player's piece
/// stands sends it back to its stable. [pieces] holds each player's
/// pieces: 0 in the stable, 1 to [horsesTrack] on the track counted from
/// their start, [horsesHome] home. [starts] is where each player's track
/// starts. Returns the pieces after the move and how many were sent back.
(List<List<int>>, int) horsesMove(
  List<List<int>> pieces,
  List<int> starts,
  int player,
  int die,
) {
  final mine = [...pieces[player]];
  final stable = mine.indexOf(0);
  int? moved;
  if (die == 6 && stable != -1) {
    mine[stable] = 1;
    moved = stable;
  } else {
    var lead = -1;
    for (final (i, p) in mine.indexed) {
      if (p >= 1 && p <= horsesTrack && (lead == -1 || p > mine[lead])) {
        lead = i;
      }
    }
    if (lead != -1) {
      mine[lead] = mine[lead] + die > horsesTrack
          ? horsesHome
          : mine[lead] + die;
      moved = lead;
    }
  }
  final result = [
    for (final (i, theirs) in pieces.indexed) i == player ? mine : [...theirs],
  ];
  if (moved == null || mine[moved] == horsesHome) return (result, 0);
  int square(int who, int progress) =>
      (starts[who] + progress - 1) % horsesTrack;
  final landing = square(player, mine[moved]);
  var captured = 0;
  for (final (who, theirs) in result.indexed) {
    if (who == player) continue;
    for (final (i, p) in theirs.indexed) {
      if (p >= 1 && p <= horsesTrack && square(who, p) == landing) {
        theirs[i] = 0;
        captured++;
      }
    }
  }
  return (result, captured);
}
