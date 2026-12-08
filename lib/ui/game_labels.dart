import '../l10n/l10n.dart';
import '../session/session.dart';

/// "Cricket" or "Cut-Throat", as the setup, the board and the history say.
String variantLabel(CricketVariant variant, AppLocalizations l10n) =>
    switch (variant) {
      CricketVariant.standard => l10n.kindCricket,
      CricketVariant.cutThroat => l10n.configCutThroat,
    };

/// "501 Double-out", "301 Straight-out · 1er à 3", "Cricket", …
String configLabel(
  GameConfig config,
  AppLocalizations l10n,
) => switch (config) {
  final X01Config config => [
    config.doubleIn
        ? l10n.configX01DoubleIn(
            config.startScore,
            outRuleLabel(config.outRule, l10n),
          )
        : l10n.configX01(config.startScore, outRuleLabel(config.outRule, l10n)),
    if (config.legsToWin > 1) l10n.setupLegsFirstTo(config.legsToWin),
    if (config.setsToWin > 1) l10n.setupSets(config.setsToWin),
  ].join(' · '),
  CricketConfig(:final variant) => variantLabel(variant, l10n),
  ShanghaiConfig(:final length, :final instantShanghai) => [
    '${l10n.kindShanghai} ${switch (length) {
      ShanghaiLength.oneToSeven => '1–7',
      ShanghaiLength.fourteenToTwenty => '14–20',
      ShanghaiLength.oneToTwenty => '1–20',
    }}',
    if (!instantShanghai) l10n.configNoInstant,
  ].join(' · '),
  KillerConfig(:final lives, :final doublesToKiller) =>
    '${l10n.kindKiller} ${l10n.configLives(lives)}'
        '${doublesToKiller == 1 ? '' : ' · ${l10n.configKillerDoubles(doublesToKiller)}'}',
  HalveItConfig() => l10n.kindHalveIt,
  GolfConfig(:final holes) => '${l10n.kindGolf} ${l10n.setupHoles(holes)}',
  AroundTheClockConfig(:final finishOnBull) =>
    '${l10n.kindAroundTheClock}${finishOnBull ? ' · ${l10n.configBull}' : ''}',
  Bobs27Config() => l10n.kindBobs27,
  CountUpConfig(:final rounds) =>
    '${l10n.kindCountUp} ${l10n.setupRounds(rounds)}',
  BaseballConfig() => l10n.kindBaseball,
  HitAndBeatConfig(:final lives) =>
    '${l10n.kindHitAndBeat} ${l10n.configLives(lives)}',
  PowersOfTwoConfig(:final start) => '${l10n.kindPowersOfTwo} $start',
  BeerTapConfig(:final rounds) =>
    '${l10n.kindBeerTap} ${l10n.setupRounds(rounds)}',
  CombatConfig(:final lives) => '${l10n.kindCombat} ${l10n.configLives(lives)}',
  RadarConfig(:final rounds) => '${l10n.kindRadar} ${l10n.setupRounds(rounds)}',
  MinigolfConfig(:final holes) =>
    '${l10n.kindMinigolf} ${l10n.setupHoles(holes)}',
  FootballConfig(:final rounds) =>
    '${l10n.kindFootball} ${l10n.setupRounds(rounds)}',
  WarlordConfig(:final rounds) =>
    '${l10n.kindWarlord} ${l10n.setupRounds(rounds)}',
  HorsesConfig(:final pieces) =>
    '${l10n.kindHorses} ${l10n.setupPieces(pieces)}',
};

/// "X01", "Cricket", …: the game as the setup offers it.
String kindLabel(GameKind kind, AppLocalizations l10n) => switch (kind) {
  GameKind.x01 => l10n.kindX01,
  GameKind.cricket => l10n.kindCricket,
  GameKind.shanghai => l10n.kindShanghai,
  GameKind.killer => l10n.kindKiller,
  GameKind.halveIt => l10n.kindHalveIt,
  GameKind.golf => l10n.kindGolf,
  GameKind.aroundTheClock => l10n.kindAroundTheClock,
  GameKind.bobs27 => l10n.kindBobs27,
  GameKind.countUp => l10n.kindCountUp,
  GameKind.baseball => l10n.kindBaseball,
  GameKind.hitAndBeat => l10n.kindHitAndBeat,
  GameKind.powersOfTwo => l10n.kindPowersOfTwo,
  GameKind.beerTap => l10n.kindBeerTap,
  GameKind.combat => l10n.kindCombat,
  GameKind.radar => l10n.kindRadar,
  GameKind.minigolf => l10n.kindMinigolf,
  GameKind.football => l10n.kindFootball,
  GameKind.warlord => l10n.kindWarlord,
  GameKind.horses => l10n.kindHorses,
};

/// "Ana 2 · Bob 1": the legs each of [players] won in the match; with
/// sets, "Ana 1 (2) · Bob 0 (1)": sets, then the legs of the set.
String matchScoreLabel(MatchScore match, List<Player> players) => [
  for (final player in players)
    match.config.setsToWin > 1
        ? '${player.name} ${match.setsOf(player)} (${match.legsOf(player)})'
        : '${player.name} ${match.legsOf(player)}',
].join(' · ');

/// "Manches" or, with sets, "Sets (manches)": what a match score counts.
String matchScoreHeading(MatchScore match, AppLocalizations l10n) =>
    match.config.setsToWin > 1
    ? l10n.configMatchSetsHeading
    : l10n.configMatchLegsHeading;

/// "Manches : Ana 2 · Bob 1": the match score under its heading.
String matchScoreLine(
  MatchScore match,
  List<Player> players,
  AppLocalizations l10n,
) => l10n.gameMatchScore(
  matchScoreHeading(match, l10n),
  matchScoreLabel(match, players),
);

/// "Double-out", "Master-out", "Straight-out".
String outRuleLabel(OutRule rule, AppLocalizations l10n) => switch (rule) {
  OutRule.straight => l10n.configOutStraight,
  OutRule.double => l10n.configOutDouble,
  OutRule.master => l10n.configOutMaster,
};
