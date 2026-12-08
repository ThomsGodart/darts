import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../account/account_controller.dart';
import '../friends/friends_gateway.dart';
import '../friends/friends_screen.dart' show showAddFriendDialog;
import '../l10n/l10n.dart';
import '../session/session.dart';
import '../theme/darts_space.dart';
import '../ui/section_title.dart';
import '../ui/avatar_book.dart';
import '../ui/avatar_picker.dart';
import '../ui/game_icons.dart';
import '../ui/game_labels.dart';
import '../ui/player_avatar.dart';
import 'rules_form.dart';
import 'setup_controller.dart';

/// The three steps of a new session, in order.
enum SetupStep { players, game, rules }

/// Picks who plays and in which order, then the game, then its rules, in
/// three steps; pops a [GameSetup] from the last one. Back goes to the
/// previous step and, from the first, closes the screen. Whoever creates
/// [controller] disposes it.
class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.controller,
    this.account,
    this.initialStep = SetupStep.players,
  });

  final SetupController controller;

  /// The signed-in account: lets the pick add a friend, when it can.
  final AccountController? account;

  /// The step the screen opens on: the game for a next game of the same
  /// players.
  final SetupStep initialStep;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  SetupController get setup => widget.controller;

  late SetupStep _step = widget.initialStep;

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

  void _goTo(SetupStep step) => setState(() => _step = step);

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
          _withAccountBadge(
            l10n,
            player,
            PlayerAvatar(player: player, size: 24),
          ),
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

  /// [avatar] with a small badge when [player] has an account: a friend,
  /// or the signed-in person's own player.
  Widget _withAccountBadge(
    AppLocalizations l10n,
    Player player,
    Widget avatar,
  ) {
    if (!player.isFriend && !setup.isOwn(player)) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          end: -DartsSpace.xs,
          bottom: -DartsSpace.xs,
          child: Semantics(
            label: l10n.setupHasAccount,
            child: Icon(
              Icons.verified_user,
              key: Key('account-badge-${player.id}'),
              size: DartsSpace.md,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  /// Whether a friend can be added from here: signed in, with friends
  /// support, and the account reachable.
  bool get _canAddFriend {
    final account = widget.account;
    return account != null &&
        account.user != null &&
        account.friends != null &&
        account.status != SyncStatus.failed;
  }

  /// The same dialog as the Amis screen; once the request is made, a sync
  /// brings in the friends and the list is read again.
  Future<void> _addFriend() async {
    final account = widget.account!;
    final outcome = await showAddFriendDialog(
      context,
      send: account.friends!.request,
    );
    if (outcome == null || !mounted) return;
    _say(
      outcome == FriendRequestOutcome.friends
          ? context.l10n.friendsNowFriends
          : context.l10n.friendsRequestSent,
    );
    try {
      await account.sync();
    } catch (error) {
      debugPrint('Setup: sync after a friend request failed: $error');
      if (mounted) _say(context.l10n.friendsSyncFailed);
    }
    if (mounted) await setup.load();
  }

  /// A heading over a group of players.
  Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(
      top: DartsSpace.sectionAbove,
      bottom: DartsSpace.sectionBelow,
    ),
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

  Widget _searchField(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: DartsSpace.itemGap),
    child: TextField(
      key: const Key('players-search'),
      decoration: InputDecoration(
        labelText: context.l10n.setupSearchLabel,
        prefixIcon: const Icon(Icons.search),
      ),
      onChanged: (value) => setState(() => _query = value),
    ),
  );

  Widget _noMatch(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: DartsSpace.md),
    child: Text(context.l10n.setupSearchNone),
  );

  /// A message under the screen, about what cannot be picked.
  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      // Back steps back; only from the first step does it leave the setup.
      canPop: _step == SetupStep.players,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(SetupStep.values[_step.index - 1]);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(switch (_step) {
            SetupStep.players => l10n.setupPlayersTitle,
            SetupStep.game => l10n.setupStepGame,
            SetupStep.rules => l10n.setupStepRules,
          }),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: DartsSpace.lg),
                child: Text(
                  l10n.setupStepCount(_step.index + 1),
                  key: const Key('setup-step'),
                ),
              ),
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: Listenable.merge([setup, ?widget.account]),
          builder: (context, _) => switch (_step) {
            SetupStep.players => _playersStep(context),
            SetupStep.game => _gameStep(context),
            SetupStep.rules => _rulesStep(context),
          },
        ),
        bottomNavigationBar: switch (_step) {
          SetupStep.game => null,
          _ => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(DartsSpace.lg),
              child: ListenableBuilder(
                listenable: setup,
                builder: (context, _) => switch (_step) {
                  SetupStep.players => _playersBar(context),
                  _ => _rulesBar(context),
                },
              ),
            ),
          ),
        },
      ),
    );
  }

  Widget _playersStep(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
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
            child: Column(
              children: [
                Text(
                  l10n.setupLoadFailed,
                  key: const Key('setup-catalog-error'),
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                TextButton(
                  key: const Key('setup-catalog-retry'),
                  onPressed: setup.load,
                  child: Text(l10n.setupLoadRetry),
                ),
              ],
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
        const SizedBox(height: DartsSpace.sectionAbove),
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
        const SizedBox(height: DartsSpace.fieldGap),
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
            if (_canAddFriend)
              ActionChip(
                key: const Key('setup-add-friend'),
                avatar: const Icon(Icons.person_add_alt_1),
                label: Text(l10n.friendsAdd),
                onPressed: _addFriend,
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
          SectionTitle(l10n.setupOrderTitle),
          Text(
            l10n.setupOrderHint,
            key: const Key('reorder-hint'),
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: DartsSpace.itemGap),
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
          SectionTitle(l10n.setupTeamsTitle),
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
              padding: const EdgeInsets.only(top: DartsSpace.fieldGap),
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
      ],
    );
  }

  Widget _playersBar(BuildContext context) {
    final l10n = context.l10n;
    final reason = switch (setup.playersProblem) {
      _ when setup.loading || setup.loadFailed => null,
      SetupProblem.emptyTeam => l10n.setupProblemEmptyTeam,
      null => null,
      _ => l10n.setupNextNeedPlayer,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          key: const Key('setup-next'),
          onPressed: setup.playersProblem == null
              ? () => _goTo(SetupStep.game)
              : null,
          child: Text(l10n.setupNext(setup.sides.length)),
        ),
        if (reason != null)
          Padding(
            padding: const EdgeInsets.only(top: DartsSpace.itemGap),
            child: Text(
              reason,
              key: const Key('setup-next-reason'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  /// A game picked on the grid: its rules next, unless the sides cannot
  /// play it, and then why is said.
  void _pickKind(GameKind kind) {
    if (setup.problemFor(kind) case final problem?) {
      _say(_problemText(context.l10n, setup, kind, problem) ?? '');
      return;
    }
    setup.kind = kind;
    _goTo(SetupStep.rules);
  }

  void _pickRandom() {
    if (!setup.canPickRandom) {
      _say(context.l10n.setupRandomNone);
      return;
    }
    setup.pickRandom();
    _goTo(SetupStep.rules);
  }

  Widget _gameStep(BuildContext context) {
    final l10n = context.l10n;
    if (setup.loading) {
      return const Center(
        child: SizedBox(
          key: Key('setup-catalog-loading'),
          width: DartsSpace.tap,
          height: DartsSpace.tap,
          child: CircularProgressIndicator(),
        ),
      );
    }
    return GridView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      // Three columns on a phone, more as the screen widens.
      // 96 high, taller with larger text.
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisExtent: 96 * max(1, MediaQuery.textScalerOf(context).scale(1)),
        crossAxisSpacing: DartsSpace.md,
        mainAxisSpacing: DartsSpace.md,
      ),
      children: [
        for (final kind in setup.offeredKinds)
          _GameCard(
            key: Key('game-${kind.name}'),
            icon: gameIcon(kind),
            label: kindLabel(kind, l10n),
            selected: setup.kind == kind,
            enabled: setup.problemFor(kind) == null,
            onTap: () => _pickKind(kind),
          ),
        _GameCard(
          key: const Key('random-game'),
          icon: Icons.casino_outlined,
          label: l10n.setupRandom,
          selected: false,
          enabled: setup.canPickRandom,
          onTap: _pickRandom,
        ),
      ],
    );
  }

  Widget _rulesStep(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(DartsSpace.lg),
      children: [
        Row(
          children: [
            Icon(gameIcon(setup.kind)),
            const SizedBox(width: DartsSpace.sm),
            Flexible(
              child: Text(
                kindLabel(setup.kind, l10n),
                style: textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: DartsSpace.fieldGap),
        RulesForm(setup: setup),
        if (_problemText(l10n, setup, setup.kind, setup.problem)
            case final text?)
          Padding(
            padding: const EdgeInsets.only(top: DartsSpace.fieldGap),
            child: Text(
              text,
              key: const Key('setup-problem'),
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _rulesBar(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          key: const Key('rules-button'),
          onPressed: () => showRules(context, setup.config),
          icon: const Icon(Icons.menu_book_outlined),
          label: Text(l10n.setupRulesButton),
        ),
        const SizedBox(height: DartsSpace.itemGap),
        FilledButton(
          key: const Key('setup-start'),
          onPressed: setup.canStart
              ? () => Navigator.of(context).pop(setup.result)
              : null,
          child: Text(l10n.setupStart),
        ),
      ],
    );
  }
}

/// One game of the grid (or the draw): an icon and a name. A game the sides
/// cannot play stays on the grid, dimmed; tapping it says why.
class _GameCard extends StatelessWidget {
  const _GameCard({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: Opacity(
            opacity: enabled ? 1 : 0.4,
            child: Padding(
              padding: const EdgeInsets.all(DartsSpace.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 28),
                  const SizedBox(height: DartsSpace.xs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What to tell the players about [kind] when the sides cannot play it; null
/// when it can, or when the reason needs no words: nobody picked yet.
String? _problemText(
  AppLocalizations l10n,
  SetupController setup,
  GameKind kind,
  SetupProblem? problem,
) {
  final game = kindLabel(kind, l10n);
  final config = setup.configOf(kind);
  final inTeams = setup.teamCount > 0;
  return switch (problem) {
    null => null,
    SetupProblem.emptyTeam => l10n.setupProblemEmptyTeam,
    SetupProblem.botCannotPlay => l10n.setupProblemBotCannotPlay,
    SetupProblem.tooFewSides when config.minPlayers > 1 =>
      inTeams
          ? l10n.setupProblemTooFewTeams(game, config.minPlayers)
          : l10n.setupProblemTooFewPlayers(game, config.minPlayers),
    SetupProblem.tooFewSides => null,
    SetupProblem.tooManySides =>
      inTeams
          ? l10n.setupProblemTooManyTeams(game, config.maxSides)
          : l10n.setupProblemTooManyPlayers(game, config.maxSides),
    SetupProblem.refused => l10n.setupProblemRefused,
  };
}

String? _describe(AppLocalizations l10n, PlayerNameProblem? problem) =>
    switch (problem) {
      null => null,
      PlayerNameProblem.empty => l10n.setupNameEmpty,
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

/// The levels a virtual opponent is offered at: three-dart averages.
const botAverages = [30, 40, 50, 60, 70, 80, 90];

/// How many teams a game can be asked to be played in.
const teamCounts = [2, 3, 4];
