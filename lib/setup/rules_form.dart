import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/game_labels.dart';
import '../ui/game_rules.dart';
import 'setup_controller.dart';

/// The rules of the game picked, to set: what step 3 of a new session
/// shows, starting from the rules last chosen for that game.
class RulesForm extends StatelessWidget {
  const RulesForm({super.key, required this.setup});

  final SetupController setup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...switch (setup.config) {
          final X01Config x01 => [
            SegmentedButton<int>(
              segments: [
                for (final score in X01Config.offeredStartScores)
                  ButtonSegment(value: score, label: Text('$score')),
              ],
              // A score typed in is none of the offered ones.
              emptySelectionAllowed: true,
              selected: {
                if (X01Config.offeredStartScores.contains(x01.startScore))
                  x01.startScore,
              },
              showSelectedIcon: false,
              onSelectionChanged: (s) {
                if (s.isEmpty) return;
                setup.config = x01.copyWith(startScore: s.single);
              },
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('custom-start-score'),
                onPressed: () async {
                  final score = await _askStartScore(context);
                  if (score == null) return;
                  setup.config = x01.copyWith(startScore: score);
                },
                icon: const Icon(Icons.edit_outlined),
                label: Text(
                  X01Config.offeredStartScores.contains(x01.startScore)
                      ? l10n.setupCustomScore
                      : l10n.setupStartScoreValue(x01.startScore),
                ),
              ),
            ),
            SegmentedButton<OutRule>(
              key: const Key('out-rule'),
              segments: [
                for (final rule in OutRule.values)
                  ButtonSegment(
                    value: rule,
                    label: Text(outRuleLabel(rule, l10n)),
                  ),
              ],
              selected: {x01.outRule},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  setup.config = x01.copyWith(outRule: s.single),
            ),
            SwitchListTile(
              title: Text(l10n.setupDoubleIn),
              subtitle: Text(l10n.setupDoubleInHint),
              value: x01.doubleIn,
              onChanged: (value) =>
                  setup.config = x01.copyWith(doubleIn: value),
            ),
            SwitchListTile(
              title: Text(l10n.setupCheckoutRate),
              subtitle: Text(l10n.setupCheckoutRateHint),
              value: x01.trackDoubles,
              onChanged: (value) =>
                  setup.config = x01.copyWith(trackDoubles: value),
            ),
            SegmentedButton<int>(
              key: const Key('legs-to-win'),
              segments: [
                for (final legs in X01Config.offeredLegsToWin)
                  ButtonSegment(
                    value: legs,
                    label: Text(
                      legs == 1
                          ? l10n.setupLegsOne
                          : l10n.setupLegsFirstTo(legs),
                    ),
                  ),
              ],
              selected: {x01.legsToWin},
              showSelectedIcon: false,
              // A single leg is not played in sets.
              onSelectionChanged: (s) => setup.config = x01.copyWith(
                legsToWin: s.single,
                setsToWin: s.single == 1 ? 1 : null,
              ),
            ),
            if (x01.legsToWin > 1) ...[
              const SizedBox(height: DartsSpace.sm),
              SegmentedButton<int>(
                key: const Key('sets-to-win'),
                segments: [
                  for (final sets in X01Config.offeredSetsToWin)
                    ButtonSegment(
                      value: sets,
                      label: Text(
                        sets == 1 ? l10n.setupNoSets : l10n.setupSets(sets),
                      ),
                    ),
                ],
                selected: {x01.setsToWin},
                showSelectedIcon: false,
                onSelectionChanged: (s) =>
                    setup.config = x01.copyWith(setsToWin: s.single),
              ),
            ],
          ],
          CricketConfig(:final variant, :final input) => [
            SegmentedButton<CricketVariant>(
              segments: [
                for (final variant in CricketVariant.values)
                  ButtonSegment(
                    value: variant,
                    label: Text(switch (variant) {
                      CricketVariant.standard => l10n.setupCricketStandard,
                      CricketVariant.cutThroat => l10n.setupCricketCutThroat,
                    }),
                  ),
              ],
              selected: {variant},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  setup.config = CricketConfig(variant: s.single, input: input),
            ),
            const SizedBox(height: DartsSpace.sm),
            SegmentedButton<CricketInput>(
              key: const Key('cricket-input'),
              segments: [
                for (final input in CricketInput.values)
                  ButtonSegment(
                    value: input,
                    label: Text(switch (input) {
                      CricketInput.board => l10n.setupCricketBoard,
                      CricketInput.keypad => l10n.setupCricketKeypad,
                    }),
                  ),
              ],
              selected: {input},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setup.config = CricketConfig(
                variant: variant,
                input: s.single,
              ),
            ),
          ],
          ShanghaiConfig(:final length, :final instantShanghai) => [
            SegmentedButton<ShanghaiLength>(
              segments: [
                for (final length in ShanghaiLength.values)
                  ButtonSegment(
                    value: length,
                    label: Text(switch (length) {
                      ShanghaiLength.oneToSeven => '1–7',
                      ShanghaiLength.fourteenToTwenty => '14–20',
                      ShanghaiLength.oneToTwenty => '1–20',
                    }),
                  ),
              ],
              selected: {length},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setup.config = ShanghaiConfig(
                length: s.single,
                instantShanghai: instantShanghai,
              ),
            ),
            SwitchListTile(
              title: Text(l10n.setupShanghaiInstant),
              value: instantShanghai,
              onChanged: (value) => setup.config = ShanghaiConfig(
                length: length,
                instantShanghai: value,
              ),
            ),
          ],
          KillerConfig(:final lives, :final doublesToKiller) => [
            SegmentedButton<int>(
              segments: [
                for (final lives in KillerConfig.livesOptions)
                  ButtonSegment(
                    value: lives,
                    label: Text(l10n.setupLives(lives)),
                  ),
              ],
              selected: {lives},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setup.config = KillerConfig(
                lives: s.single,
                doublesToKiller: doublesToKiller,
              ),
            ),
            const SizedBox(height: DartsSpace.sm),
            SegmentedButton<int>(
              segments: [
                for (final doubles in KillerConfig.doublesToKillerOptions)
                  ButtonSegment(
                    value: doubles,
                    label: Text(l10n.setupDoubles(doubles)),
                  ),
              ],
              selected: {doublesToKiller},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setup.config = KillerConfig(
                lives: lives,
                doublesToKiller: s.single,
              ),
            ),
          ],
          HalveItConfig() => [],
          GolfConfig(:final holes) => [
            SegmentedButton<int>(
              segments: [
                for (final holes in GolfConfig.holesOptions)
                  ButtonSegment(
                    value: holes,
                    label: Text(l10n.setupHoles(holes)),
                  ),
              ],
              selected: {holes},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  setup.config = GolfConfig(holes: s.single),
            ),
          ],
          AroundTheClockConfig(:final finishOnBull) => [
            SwitchListTile(
              title: Text(l10n.setupFinishOnBull),
              value: finishOnBull,
              onChanged: (value) =>
                  setup.config = AroundTheClockConfig(finishOnBull: value),
            ),
          ],
          Bobs27Config() => [],
          CountUpConfig(:final rounds) => [
            SegmentedButton<int>(
              segments: [
                for (final rounds in CountUpConfig.roundsOptions)
                  ButtonSegment(
                    value: rounds,
                    label: Text(l10n.setupRounds(rounds)),
                  ),
              ],
              selected: {rounds},
              showSelectedIcon: false,
              onSelectionChanged: (s) =>
                  setup.config = CountUpConfig(rounds: s.single),
            ),
          ],
          BaseballConfig() => [],
          HitAndBeatConfig(:final lives) => [
            _choice<int>(
              options: HitAndBeatConfig.livesOptions,
              selected: lives,
              label: l10n.setupLives,
              onSelected: (lives) =>
                  setup.config = HitAndBeatConfig(lives: lives),
            ),
          ],
          PowersOfTwoConfig(:final start) => [
            _choice<int>(
              options: PowersOfTwoConfig.startOptions,
              selected: start,
              label: (start) => '$start',
              onSelected: (start) =>
                  setup.config = PowersOfTwoConfig(start: start),
            ),
          ],
          BeerTapConfig(:final rounds) => [
            _choice<int>(
              options: BeerTapConfig.roundsOptions,
              selected: rounds,
              label: l10n.setupRounds,
              onSelected: (rounds) =>
                  setup.config = BeerTapConfig(rounds: rounds),
            ),
          ],
          MinigolfConfig(:final holes) => [
            _choice<int>(
              options: MinigolfConfig.holesOptions,
              selected: holes,
              label: l10n.setupHoles,
              onSelected: (holes) =>
                  setup.config = MinigolfConfig(holes: holes),
            ),
          ],
          FootballConfig(:final rounds) => [
            _choice<int>(
              options: FootballConfig.roundsOptions,
              selected: rounds,
              label: l10n.setupRounds,
              onSelected: (rounds) =>
                  setup.config = FootballConfig(rounds: rounds),
            ),
          ],
          WarlordConfig(:final rounds) => [
            _choice<int>(
              options: WarlordConfig.roundsOptions,
              selected: rounds,
              label: l10n.setupRounds,
              onSelected: (rounds) =>
                  setup.config = WarlordConfig(rounds: rounds),
            ),
          ],
          HorsesConfig(:final pieces) => [
            _choice<int>(
              options: HorsesConfig.piecesOptions,
              selected: pieces,
              label: l10n.setupPieces,
              onSelected: (pieces) =>
                  setup.config = HorsesConfig(pieces: pieces),
            ),
          ],
          RadarConfig(:final rounds) => [
            _choice<int>(
              options: RadarConfig.roundsOptions,
              selected: rounds,
              label: l10n.setupRounds,
              onSelected: (rounds) =>
                  setup.config = RadarConfig(rounds: rounds),
            ),
          ],
          CombatConfig(:final lives) => [
            _choice<int>(
              options: CombatConfig.livesOptions,
              selected: lives,
              label: l10n.setupLives,
              onSelected: (lives) => setup.config = CombatConfig(lives: lives),
            ),
          ],
        },
      ],
    );
  }
}

/// Asks for an X01 start score; null if dismissed or not a score.
Future<int?> _askStartScore(BuildContext context) async {
  final typed = await showDialog<String>(
    context: context,
    builder: (context) {
      var text = '';
      return AlertDialog(
        title: Text(context.l10n.setupStartScoreTitle),
        content: TextField(
          key: const Key('start-score-field'),
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: context.l10n.setupStartScoreHint,
          ),
          onChanged: (value) => text = value,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(text),
            child: Text(context.l10n.setupStartScoreConfirm),
          ),
        ],
      );
    },
  );
  final score = int.tryParse(typed?.trim() ?? '');
  if (score == null || !X01Config(startScore: score).isValid) return null;
  // Past this the scoreboard and the stats stop making sense.
  return score > 9999 ? null : score;
}

/// Spells out the rules of the game about to start, as set up.
Future<void> showRules(BuildContext context, GameConfig config) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('rules-dialog'),
      title: Text(
        context.l10n.setupRulesTitle(configLabel(config, context.l10n)),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final rule in gameRules(config, context.l10n))
              Padding(
                padding: const EdgeInsets.only(bottom: DartsSpace.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(rule)),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.setupRulesGotIt),
        ),
      ],
    ),
  );
}

/// One choice among [options], as the setup offers a game's rules.
Widget _choice<T>({
  required List<T> options,
  required T selected,
  required String Function(T) label,
  required ValueChanged<T> onSelected,
}) => SegmentedButton<T>(
  segments: [
    for (final option in options)
      ButtonSegment(value: option, label: Text(label(option))),
  ],
  selected: {selected},
  showSelectedIcon: false,
  onSelectionChanged: (s) => onSelected(s.single),
);
