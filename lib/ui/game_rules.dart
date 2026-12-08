import '../l10n/l10n.dart';
import '../session/session.dart';

/// The rules of a game played with [config], one statement per entry:
/// short sentences a first-time player can follow, with an example where
/// the scoring is not obvious.
List<String> gameRules(GameConfig config, AppLocalizations l10n) =>
    switch (config) {
      final X01Config config => [
        l10n.rulesX01Start(config.startScore),
        l10n.rulesX01Win,
        ...switch (config.outRule) {
          OutRule.straight => [
            l10n.rulesX01StraightOut,
            l10n.rulesX01StraightBust,
          ],
          OutRule.double => [
            l10n.rulesX01DoubleOut,
            l10n.rulesX01DoubleOutExample,
            l10n.rulesX01DoubleOutBust,
          ],
          OutRule.master => [
            l10n.rulesX01MasterOut,
            l10n.rulesX01MasterOutExample,
            l10n.rulesX01MasterOutBust,
          ],
        },
        if (config.doubleIn) l10n.rulesX01DoubleIn,
        if (config.legsToWin > 1)
          config.setsToWin > 1
              ? l10n.rulesX01MatchSets(config.legsToWin, config.setsToWin)
              : l10n.rulesX01MatchLegs(config.legsToWin),
        if (config.isMatch) l10n.rulesX01LegStarter,
      ],
      CricketConfig(:final variant) => [
        l10n.rulesCricketNumbers,
        l10n.rulesCricketMarks,
        l10n.rulesCricketClosed,
        ...switch (variant) {
          CricketVariant.standard => [
            l10n.rulesCricketStdScoring,
            l10n.rulesCricketStdExample,
            l10n.rulesCricketStdDead,
            l10n.rulesCricketStdWin,
          ],
          CricketVariant.cutThroat => [
            l10n.rulesCricketCutScoring,
            l10n.rulesCricketCutExample,
            l10n.rulesCricketCutDead,
            l10n.rulesCricketCutWin,
          ],
        },
      ],
      ShanghaiConfig(:final length, :final instantShanghai) => [
        l10n.rulesShanghaiRounds(
          length.numbers.length,
          length.numbers.first,
          length.numbers.last,
        ),
        l10n.rulesShanghaiDarts,
        l10n.rulesShanghaiExample,
        if (instantShanghai) l10n.rulesShanghaiInstant,
        l10n.rulesShanghaiEnd,
      ],
      KillerConfig(:final lives, :final doublesToKiller) => [
        l10n.rulesKillerSetup(minKillerPlayers, lives),
        l10n.rulesKillerDoubles,
        doublesToKiller == 1
            ? l10n.rulesKillerBecomeOne
            : l10n.rulesKillerBecomeMany(doublesToKiller),
        l10n.rulesKillerTakes,
        l10n.rulesKillerNotYet,
        l10n.rulesKillerSelf,
        l10n.rulesKillerEnd,
      ],
      HalveItConfig() => [
        l10n.rulesHalveItStart(halveItStartScore),
        l10n.rulesHalveItRounds(halveItTargets.length),
        l10n.rulesHalveItDarts,
        l10n.rulesHalveItValues,
        l10n.rulesHalveItHalve,
        l10n.rulesHalveItEnd,
      ],
      GolfConfig(:final holes) => [
        l10n.rulesGolfHoles(holes),
        l10n.rulesGolfDarts,
        l10n.rulesGolfStrokes(golfMissStrokes),
        l10n.rulesGolfEnd,
      ],
      AroundTheClockConfig(:final finishOnBull) => [
        finishOnBull ? l10n.rulesClockOrderBull : l10n.rulesClockOrder,
        l10n.rulesClockAim,
        l10n.rulesClockNext,
        l10n.rulesClockWin,
      ],
      Bobs27Config() => [
        l10n.rulesBobsStart(bobs27StartScore),
        l10n.rulesBobsRounds(bobs27Targets.length),
        l10n.rulesBobsHit,
        l10n.rulesBobsMiss,
        l10n.rulesBobsBull,
        l10n.rulesBobsOut,
        l10n.rulesBobsEnd,
      ],
      CountUpConfig(:final rounds) => [
        l10n.rulesCountUpStart,
        l10n.rulesCountUpRounds(rounds),
        l10n.rulesCountUpValue,
        l10n.rulesCountUpEnd,
      ],
      BaseballConfig() => [
        l10n.rulesBaseballInnings(baseballInnings),
        l10n.rulesBaseballRuns,
        l10n.rulesBaseballEnd(baseballInnings),
        l10n.rulesBaseballTie(baseballLastInning),
      ],
      HitAndBeatConfig(:final lives) => [
        l10n.rulesHitBeatLives(lives),
        l10n.rulesHitBeatFirst,
        l10n.rulesHitBeatNext,
        l10n.rulesHitBeatFail,
        l10n.rulesHitBeatExample,
        l10n.rulesHitBeatEnd,
      ],
      PowersOfTwoConfig(:final start) => [
        l10n.rulesPowersStart(start),
        l10n.rulesPowersTotal,
        l10n.rulesPowersExample,
        l10n.rulesPowersTooBig,
        l10n.rulesPowersWin,
      ],
      BeerTapConfig(:final rounds) => [
        l10n.rulesBeerPour(beerGlass),
        l10n.rulesBeerFull(beerGlass),
        l10n.rulesBeerSpill,
        l10n.rulesBeerRounds(rounds),
        l10n.rulesBeerEnd,
      ],
      CombatConfig(:final lives) => [
        l10n.rulesCombatSetup(lives),
        l10n.rulesCombatHit,
        l10n.rulesCombatHeal(lives),
        l10n.rulesCombatExample,
        l10n.rulesCombatEnd,
      ],
      RadarConfig(:final rounds) => [
        l10n.rulesRadarTargets,
        l10n.rulesRadarDamage,
        l10n.rulesRadarRepeat,
        l10n.rulesRadarRandom(rounds),
        l10n.rulesRadarEnd,
      ],
      MinigolfConfig(:final holes) => [
        l10n.rulesMinigolfCourse(holes),
        l10n.rulesMinigolfDirection,
        l10n.rulesMinigolfLength,
        l10n.rulesMinigolfExample,
        l10n.rulesMinigolfPutt,
        l10n.rulesMinigolfTurns,
        l10n.rulesMinigolfMax(minigolfVisitsPerHole, minigolfMaxStrokes),
        l10n.rulesMinigolfEnd,
      ],
      FootballConfig(:final rounds) => [
        l10n.rulesFootballPitch(footballGoal),
        l10n.rulesFootballDirection,
        l10n.rulesFootballZones,
        l10n.rulesFootballPush,
        l10n.rulesFootballGoal,
        l10n.rulesFootballExample,
        l10n.rulesFootballEnd(rounds),
      ],
      WarlordConfig(:final rounds) => [
        l10n.rulesWarlordStart,
        l10n.rulesWarlordNeighbours,
        l10n.rulesWarlordClaim,
        l10n.rulesWarlordFortify,
        l10n.rulesWarlordAttack,
        l10n.rulesWarlordNothing,
        l10n.rulesWarlordOut,
        l10n.rulesWarlordEnd(warlordMajority, rounds),
      ],
      HorsesConfig(:final pieces) => [
        l10n.rulesHorsesSetup(pieces),
        l10n.rulesHorsesTrack(horsesTrack),
        l10n.rulesHorsesDice,
        l10n.rulesHorsesSix,
        l10n.rulesHorsesHome,
        l10n.rulesHorsesCapture,
        l10n.rulesHorsesExample,
        l10n.rulesHorsesEnd(pieces),
      ],
    };
