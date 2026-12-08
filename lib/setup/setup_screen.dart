import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/avatar_book.dart';
import '../ui/avatar_picker.dart';
import '../ui/game_labels.dart';
import '../ui/game_rules.dart';
import '../ui/player_avatar.dart';
import 'setup_controller.dart';

/// Picks who plays, in which order, and the rules; pops a [GameSetup].
/// Whoever creates [controller] disposes it.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.controller, this.title});

  final SetupController controller;

  /// The screen's title; a new session's when not given.
  final String? title;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  SetupController get setup => widget.controller;

  final _newName = TextEditingController();
  PlayerNameProblem? _newNameProblem;

  /// What is typed in the search of the other players.
  String _query = '';

  /// Whether the folded section of the other players is open.
  bool _othersOpen = false;

  @override
  void initState() {
    super.initState();
    setup.load();
  }

  @override
  void dispose() {
    _newName.dispose();
    super.dispose();
  }

  Future<void> _addPlayer() async {
    final problem = await setup.addPlayer(_newName.text);
    if (!mounted) return;
    setState(() => _newNameProblem = problem);
    if (problem == null) _newName.clear();
  }

  Future<void> _rename(Player player) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(initial: player.name),
    );
    if (name == null || !mounted) return;
    final problem = await setup.renamePlayer(player, name);
    if (problem != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_describe(context.l10n, problem)!)),
      );
    }
  }

  Future<void> _pickAvatar(Player player) async {
    final choice = await showAvatarPicker(context, player);
    if (choice == null || !mounted) return;
    await setup.setAvatar(player, icon: choice.icon, color: choice.color);
    if (mounted) unawaited(AvatarBookScope.maybeOf(context)?.load());
  }

  Future<void> _remove(Player player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.setupRemoveTitle(player.name)),
        content: Text(context.l10n.setupRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) await setup.removePlayer(player);
  }

  /// Asks for a level, then picks a virtual opponent of that level.
  Future<void> _addBot() async {
    final average = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.setupBotLevelTitle),
        children: [
          for (final average in botAverages)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(average),
              child: Text(context.l10n.setupBotAverage(average)),
            ),
        ],
      ),
    );
    if (average == null) return;
    final bot = Player.bot(average);
    if (!setup.isPicked(bot)) setup.toggle(bot);
  }

  Widget _playerTile(BuildContext context, Player player) {
    final l10n = context.l10n;
    return CheckboxListTile(
      value: setup.isPicked(player),
      onChanged: setup.canPick(player) ? (_) => setup.toggle(player) : null,
      title: Row(
        children: [
          PlayerAvatar(player: player, size: 24),
          const SizedBox(width: DartsSpace.sm),
          Flexible(
            child: Text(
              setup.isOwn(player)
                  ? l10n.setupPlayerYou(player.name)
                  : player.name,
            ),
          ),
        ],
      ),
      controlAffinity: ListTileControlAffinity.leading,
      secondary: PopupMenuButton<void Function()>(
        tooltip: l10n.setupPlayerOptions(player.name),
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: () => _rename(player),
            child: Text(l10n.commonRename),
          ),
          PopupMenuItem(
            value: () => _pickAvatar(player),
            child: Text(l10n.avatarMenuItem),
          ),
          // The account's own player stays: it is who plays.
          if (!setup.isOwn(player))
            PopupMenuItem(
              value: () => _remove(player),
              child: Text(l10n.commonDelete),
            ),
        ],
      ),
    );
  }

  /// A heading over a group of players.
  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: DartsSpace.md),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  /// The players: own first, then friends, then those who played lately;
  /// the others are folded away (with a search from 8 players), but
  /// whoever is picked stays in sight.
  List<Widget> _playerSections(BuildContext context) {
    final l10n = context.l10n;
    final own = setup.own;
    final friends = setup.friends;
    final recent = setup.recent;
    final others = setup.others;
    final fold =
        setup.searchable &&
        (own != null || friends.isNotEmpty || recent.isNotEmpty);
    final matching = setup.othersMatching(_query);
    return [
      if (own != null) _playerTile(context, own),
      if (friends.isNotEmpty) ...[
        _heading(context, l10n.setupSectionFriends),
        for (final player in friends) _playerTile(context, player),
      ],
      if (recent.isNotEmpty) ...[
        _heading(context, l10n.setupSectionRecent),
        for (final player in recent) _playerTile(context, player),
      ],
      if (!fold) ...[
        if (setup.searchable) _searchField(context),
        for (final player in matching) _playerTile(context, player),
        if (setup.searchable && _query.isNotEmpty && matching.isEmpty)
          _noMatch(context),
      ] else if (others.isNotEmpty) ...[
        // Folded, the picked ones stay listed above the fold.
        if (!_othersOpen)
          for (final player in others.where(setup.isPicked))
            _playerTile(context, player),
        ExpansionTile(
          key: const Key('others-tile'),
          title: Text(l10n.setupSectionOthers(others.length)),
          tilePadding: EdgeInsets.zero,
          initiallyExpanded: _othersOpen,
          onExpansionChanged: (open) => setState(() => _othersOpen = open),
          children: [
            _searchField(context),
            for (final player in matching) _playerTile(context, player),
            if (_query.isNotEmpty && matching.isEmpty) _noMatch(context),
          ],
        ),
      ],
    ];
  }

  Widget _searchField(BuildContext context) => TextField(
    key: const Key('players-search'),
    decoration: InputDecoration(
      labelText: context.l10n.setupSearchLabel,
      prefixIcon: const Icon(Icons.search),
    ),
    onChanged: (value) => setState(() => _query = value),
  );

  Widget _noMatch(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: DartsSpace.md),
    child: Text(context.l10n.setupSearchNone),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l10n.setupTitleNewSession)),
      body: ListenableBuilder(
        listenable: setup,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(DartsSpace.lg),
          children: [
            Text(l10n.setupPlayersTitle, style: textTheme.titleLarge),
            if (setup.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: DartsSpace.lg),
                child: Center(
                  child: SizedBox(
                    key: Key('setup-catalog-loading'),
                    width: DartsSpace.tap,
                    height: DartsSpace.tap,
                    child: CircularProgressIndicator(),
                  ),
                ),
              )
            else if (setup.loadFailed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: DartsSpace.md),
                child: Text(
                  l10n.setupLoadFailed,
                  key: const Key('setup-catalog-error'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              )
            else if (setup.players.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: DartsSpace.md),
                child: Text(
                  l10n.setupNoPlayers,
                  key: const Key('setup-catalog-empty'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              ..._playerSections(context),
            TextField(
              controller: _newName,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.setupAddPlayerLabel,
                errorText: _describe(l10n, _newNameProblem),
                suffixIcon: IconButton(
                  tooltip: l10n.setupAddTooltip,
                  icon: const Icon(Icons.person_add),
                  onPressed: _addPlayer,
                ),
              ),
              onSubmitted: (_) => _addPlayer(),
            ),
            const SizedBox(height: DartsSpace.sm),
            Wrap(
              spacing: DartsSpace.sm,
              runSpacing: DartsSpace.sm,
              children: [
                for (final bot in setup.picked.where((p) => p.isBot))
                  InputChip(
                    avatar: const Icon(Icons.smart_toy_outlined),
                    label: Text(bot.name),
                    deleteButtonTooltipMessage: l10n.setupRemoveBot(bot.name),
                    onDeleted: () => setup.toggle(bot),
                  ),
                ActionChip(
                  key: const Key('add-bot'),
                  avatar: const Icon(Icons.add),
                  label: Text(l10n.setupVirtualOpponent),
                  onPressed: _addBot,
                ),
              ],
            ),
            if (setup.picked.length > 1) ...[
              const SizedBox(height: DartsSpace.xl),
              Text(l10n.setupOrderTitle, style: textTheme.titleLarge),
              Text(
                l10n.setupOrderHint,
                key: const Key('reorder-hint'),
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                // The handle moves a row at once; the rest of the row moves
                // it after a hold, so that sliding over it still scrolls.
                buildDefaultDragHandles: false,
                onReorderItem: setup.reorder,
                children: [
                  for (final (i, player) in setup.picked.indexed)
                    ReorderableDelayedDragStartListener(
                      key: ValueKey(player.id),
                      index: i,
                      child: ListTile(
                        leading: Text('${i + 1}', style: textTheme.titleMedium),
                        title: Text(player.name),
                        trailing: ReorderableDragStartListener(
                          index: i,
                          child: Tooltip(
                            message: l10n.setupMovePlayer(player.name),
                            child: const SizedBox(
                              width: DartsSpace.tap,
                              height: DartsSpace.tap,
                              child: Icon(Icons.drag_handle),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            // Two players are two sides already: teams start at three.
            if (setup.picked.length > 2) ...[
              const SizedBox(height: DartsSpace.xl),
              Text(l10n.setupTeamsTitle, style: textTheme.titleLarge),
              const SizedBox(height: DartsSpace.sm),
              SegmentedButton<int>(
                key: const Key('team-count'),
                segments: [
                  ButtonSegment(value: 0, label: Text(l10n.setupTeamsNone)),
                  for (final count in teamCounts)
                    // No more teams than there are players to fill them.
                    ButtonSegment(
                      value: count,
                      enabled: count <= setup.picked.length,
                      label: Text(l10n.setupTeamCount(count)),
                    ),
                ],
                selected: {setup.teamCount},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setup.teamCount = s.single,
              ),
              if (setup.teamCount > 0) ...[
                for (final player in setup.picked)
                  ListTile(
                    title: Text(player.name),
                    trailing: SegmentedButton<int>(
                      key: ValueKey('team-of-${player.id}'),
                      segments: [
                        for (var team = 0; team < setup.teamCount; team++)
                          ButtonSegment(
                            value: team,
                            label: Text('${team + 1}'),
                            tooltip: l10n.setupTeamName(team + 1),
                          ),
                      ],
                      selected: {setup.teamOf(player)},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => setup.assign(player, s.single),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: DartsSpace.xs),
                  child: Text(
                    [
                      for (final (i, side) in setup.sides.indexed)
                        l10n.setupTeamSummary(i + 1, side.name),
                    ].join('\n'),
                    key: const Key('teams-summary'),
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ],
            const SizedBox(height: DartsSpace.xl),
            Text(l10n.setupGameTitle, style: textTheme.titleLarge),
            const SizedBox(height: DartsSpace.sm),
            Wrap(
              spacing: DartsSpace.sm,
              runSpacing: DartsSpace.sm,
              children: [
                for (final kind in setup.offeredKinds)
                  ChoiceChip(
                    label: Text(kindLabel(kind, l10n)),
                    selected: setup.kind == kind,
                    onSelected: (_) => setup.kind = kind,
                  ),
                ActionChip(
                  key: const Key('random-game'),
                  avatar: const Icon(Icons.casino_outlined),
                  label: Text(l10n.setupRandom),
                  tooltip: l10n.setupRandomTooltip,
                  onPressed: setup.canPickRandom ? setup.pickRandom : null,
                ),
              ],
            ),
            const SizedBox(height: DartsSpace.sm),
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
                          CricketVariant.cutThroat =>
                            l10n.setupCricketCutThroat,
                        }),
                      ),
                  ],
                  selected: {variant},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setup.config = CricketConfig(
                    variant: s.single,
                    input: input,
                  ),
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
                  onSelected: (lives) =>
                      setup.config = CombatConfig(lives: lives),
                ),
              ],
            },
            if (_problemText(l10n, setup) case final text?)
              Padding(
                padding: const EdgeInsets.only(top: DartsSpace.sm),
                child: Text(
                  text,
                  key: const Key('setup-problem'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DartsSpace.lg),
          child: ListenableBuilder(
            listenable: setup,
            builder: (context, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextButton.icon(
                  key: const Key('rules-button'),
                  onPressed: () => _showRules(context, setup.config),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: Text(l10n.setupRulesButton),
                ),
                FilledButton(
                  onPressed: setup.canStart
                      ? () => Navigator.of(context).pop(setup.result)
                      : null,
                  child: Text(l10n.setupStart),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What to tell the players about a setup that cannot start; null when it
/// can, or when the reason needs no words: nobody picked yet.
String? _problemText(AppLocalizations l10n, SetupController setup) {
  final game = kindLabel(setup.kind, l10n);
  final inTeams = setup.teamCount > 0;
  return switch (setup.problem) {
    null => null,
    SetupProblem.emptyTeam => l10n.setupProblemEmptyTeam,
    SetupProblem.botCannotPlay => l10n.setupProblemBotCannotPlay,
    SetupProblem.tooFewSides when setup.config.minPlayers > 1 =>
      inTeams
          ? l10n.setupProblemTooFewTeams(game, setup.config.minPlayers)
          : l10n.setupProblemTooFewPlayers(game, setup.config.minPlayers),
    SetupProblem.tooFewSides => null,
    SetupProblem.tooManySides =>
      inTeams
          ? l10n.setupProblemTooManyTeams(game, setup.config.maxSides)
          : l10n.setupProblemTooManyPlayers(game, setup.config.maxSides),
    SetupProblem.refused => l10n.setupProblemRefused,
  };
}

String? _describe(AppLocalizations l10n, PlayerNameProblem? problem) =>
    switch (problem) {
      null => null,
      PlayerNameProblem.empty => l10n.setupNameEmpty,
      PlayerNameProblem.taken => l10n.setupNameTaken,
    };

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.commonRename),
      content: TextField(
        controller: _name,
        autofocus: true,
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_name.text),
          child: Text(context.l10n.commonRename),
        ),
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

/// The levels a virtual opponent is offered at: three-dart averages.
const botAverages = [30, 40, 50, 60, 70, 80, 90];

/// How many teams a game can be asked to be played in.
const teamCounts = [2, 3, 4];

/// Spells out the rules of the game about to start, as set up.
Future<void> _showRules(BuildContext context, GameConfig config) {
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
