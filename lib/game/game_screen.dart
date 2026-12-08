import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme/darts_space.dart';
import '../theme/darts_tokens.dart';
import '../session/session.dart';
import '../session_controller.dart';
import '../session_launcher.dart';
import '../settings/app_settings.dart';
import '../share/session_share.dart';
import '../ui/game_labels.dart';
import '../ui/game_stats.dart';
import '../ui/persist_failure_banner.dart';
import '../ui/stats_table_view.dart';
import 'bot_driver.dart';
import 'cricket_board.dart';
import 'game_bar.dart';
import 'game_shell.dart';
import 'golf_board.dart';
import 'halve_it_board.dart';
import 'input_pane.dart';
import 'killer_board.dart';
import 'party_boards.dart';
import 'round_boards.dart';
import 'scoreboard.dart';
import 'screen_awake.dart';
import 'shanghai_board.dart';
import 'turn_banner.dart';
import 'visit_input.dart';
import '../ui/app_fullscreen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.controller,
    this.launcher,
    this.share,
    this.onChangeSetup,
    this.onCancelGame,
    this.portraitLock = false,
    this.settings,
    this.fullscreen,
    this.screenAwake = const WakelockScreenAwake(),
    this.botDelay = const Duration(milliseconds: 900),
    this.botRandom,
  });

  final SessionController controller;

  /// When set, a storage failure banner is shown if writes stop.
  final SessionLauncher? launcher;

  /// Shares the session with other devices; null hides the option. The
  /// share of a guest makes this a guest's screen: it opens with the
  /// keyboard put away, and does not end the session.
  final SessionShare? share;

  /// Between games: lets players join, leave or reorder, or the rules
  /// change, then starts the next game. Null hides the option.
  final Future<void> Function()? onChangeSetup;

  /// Back during a game: once the game is cancelled, reopens the setup
  /// on what it was started with, and says whether another game started.
  /// Null makes Back simply leave the screen.
  final Future<bool> Function(GameSetup cancelled)? onCancelGame;

  /// Whether the screen stays in portrait when the phone is turned; it
  /// follows the phone otherwise.
  final bool portraitLock;

  /// The app's settings; the defaults when null.
  final AppSettings? settings;

  /// In-app fullscreen; null hides the control.
  final AppFullscreen? fullscreen;
  final ScreenAwake screenAwake;

  /// How long a virtual opponent takes to throw.
  final Duration botDelay;

  /// What a virtual opponent's visits are drawn from; a fresh one by
  /// default.
  final Random? botRandom;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  SessionController get controller => widget.controller;

  late final AppSettings _settings =
      widget.settings ?? AppSettings(InMemorySettingsStore());

  /// What the listener last saw, to tell a new game, a visit or an undo.
  late int _gamesSeen;
  late int _visitsSeen;
  bool _screenKeptOn = false;

  /// Name shown by the turn banner; null when no banner shows.
  String? _bannerPlayerName;

  /// The way visits open, per game: X01 and cricket on the keypad of
  /// darts, Count-Up on the totals. Once the players choose another way,
  /// the visits that follow open on it — and so does the same visit when
  /// turning the phone rebuilds its pane.
  final Map<GameKind, VisitEntry> _entry = {GameKind.countUp: VisitEntry.total};

  /// Set while Back is being handled: blocks a second one.
  bool _cancelling = false;

  /// Whether the input is put away, the game taking the whole screen:
  /// for a phone set down as the scoreboard while another one enters.
  late bool _keyboardHidden = _isGuest;

  /// Set once the screen is being left for an ended session.
  bool _leaving = false;
  int _joinedSeen = 0;

  /// Throws for the virtual opponents. A guest's waits for the device
  /// that shares to throw first, and only throws if it does not.
  late final BotDriver _bots = BotDriver(
    controller,
    delay: widget.botDelay + (_isGuest ? _guestBotWait : Duration.zero),
    random: widget.botRandom,
  );
  static const _guestBotWait = Duration(seconds: 3);

  bool get _isGuest => widget.share?.isGuest ?? false;

  /// Whether this is a guest the device that shares keeps as a screen.
  bool get _isScreenOnly => _isGuest && widget.share!.inputLocked;

  @override
  void initState() {
    super.initState();
    _gamesSeen = controller.state.games.length;
    _visitsSeen = controller.state.game?.visitsPlayed ?? 0;
    controller.addListener(_onGameChanged);
    widget.share?.addListener(_onShareChanged);
    // The game screen may rotate, unless the players locked it; home and
    // setup stay in portrait, and take it back when we leave.
    SystemChrome.setPreferredOrientations(
      widget.portraitLock
          ? const [DeviceOrientation.portraitUp]
          : const [
              DeviceOrientation.portraitUp,
              DeviceOrientation.portraitDown,
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ],
    );
    _syncScreenAwake();
    _bots;
  }

  @override
  void dispose() {
    _bots.dispose();
    controller.removeListener(_onGameChanged);
    widget.share?.removeListener(_onShareChanged);
    if (_screenKeptOn) widget.screenAwake.release();
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  /// Says when a device joins: whoever shares need not keep the code up.
  /// Rebuilds too: a guest's input may have been locked or opened.
  void _onShareChanged() {
    if (!mounted) return;
    final joined = widget.share!.joinedCount;
    if (joined > _joinedSeen) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.gameDeviceJoined)));
    }
    setState(() => _joinedSeen = joined);
  }

  void _onGameChanged() {
    final state = controller.state;
    final game = state.game;
    if (state.isEnded && !_leaving) {
      // Ended on another device sharing the session: nothing more to
      // play here.
      _leaving = true;
      // Whatever is open over the game goes with it.
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    if (game == null) {
      // The only game was cancelled: nothing to show until the next one.
      _gamesSeen = 0;
      _visitsSeen = 0;
      _syncScreenAwake();
      setState(() => _bannerPlayerName = null);
      return;
    }
    final isNewGame = state.games.length != _gamesSeen;
    if (isNewGame) {
      // A new game: nothing to announce yet.
      setState(() => _bannerPlayerName = null);
    } else if (game.visitsPlayed > _visitsSeen && !game.isFinished) {
      // Only a completed visit passes the phone on; an undo does not.
      // Stronger than a tap: the next thrower should feel the hand-off.
      if (_settings.hapticOnThrow) HapticFeedback.heavyImpact();
      // In a team, whoever of its members is up.
      setState(() => _bannerPlayerName = game.thrower.name);
    } else if (game.visitsPlayed < _visitsSeen) {
      setState(() => _bannerPlayerName = null);
    }
    _gamesSeen = state.games.length;
    _visitsSeen = game.visitsPlayed;
    _syncScreenAwake();
  }

  /// Feels like a tap on the phone, unless the players turned it off.
  void _buzz() {
    if (_settings.hapticOnThrow) HapticFeedback.lightImpact();
  }

  void _throwDart(Dart dart) {
    _buzz();
    controller.throwDart(dart);
  }

  /// Takes the latest input back, and with it whatever a virtual opponent
  /// threw since: undoing must hand the phone back to a person.
  void _undo() {
    controller.undo();
    while (controller.canUndo &&
        !controller.state.game!.isFinished &&
        controller.state.game!.thrower.isBot) {
      controller.undo();
    }
  }

  void _syncScreenAwake() {
    final inProgress =
        _settings.keepScreenOn && !(controller.state.game?.isFinished ?? true);
    if (inProgress == _screenKeptOn) return;
    _screenKeptOn = inProgress;
    inProgress ? widget.screenAwake.keepOn() : widget.screenAwake.release();
  }

  @override
  Widget build(BuildContext context) {
    final launcher = widget.launcher;
    final gameBody = ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final game = controller.state.game;
        // Cancelled, the setup of the next one is open over this screen.
        if (game == null) {
          if (!_isGuest) return const SizedBox.shrink();
          return Column(
            children: [
              GameBar(
                label: context.l10n.gameSharedSession,
                share: widget.share,
                fullscreen: widget.fullscreen,
              ),
              ShareOffLineBanner(share: widget.share!),
              Expanded(
                child: Center(
                  child: Text(
                    context.l10n.gameWaitingNext,
                    key: const Key('share-waiting'),
                  ),
                ),
              ),
            ],
          );
        }
        // A finished game shows its result whatever the screen is for.
        final keyboardHidden =
            (_keyboardHidden || _isScreenOnly) && !game.isFinished;
        final bannerPlayerName = _bannerPlayerName;
        final onUndo = controller.canUndo ? _undo : null;
        return Stack(
          children: [
            Column(
              children: [
                GameBar(
                  label: [
                    // In a match, the score matters more than the rules.
                    switch (controller.state.match) {
                      final match? => matchScoreLine(
                        match,
                        controller.state.matchPlayers,
                        context.l10n,
                      ),
                      null => configLabel(game.config, context.l10n),
                    },
                  ].join('  ·  '),
                  share: widget.share,
                  fullscreen: widget.fullscreen,
                  keyboardHidden: game.isFinished || _isScreenOnly
                      ? null
                      : _keyboardHidden,
                  onKeyboardHidden: (hidden) =>
                      setState(() => _keyboardHidden = hidden),
                ),
                if (widget.share case final share?)
                  ShareOffLineBanner(share: share),
                // A team's score has one name on it, and a session has
                // distractions: say in full view whose throw it is.
                if (game.activePlayer.isTeam && !game.isFinished)
                  _ThrowerBanner(
                    team: game.activePlayer,
                    thrower: game.thrower,
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Wide / landscape: cricket marks fill the state
                      // pane; board keys move to the input pane.
                      final splits = GameShell.splits(constraints);
                      final statePane = _statePane(
                        game,
                        keyboardHidden: keyboardHidden,
                        boardKeysOnBoard: !splits,
                      );
                      if (keyboardHidden) return statePane;
                      return GameShell(
                        statePane: statePane,
                        inputOnLeft: _settings.inputSide == InputSide.left,
                        inputPane: _inputPane(
                          context,
                          game,
                          onUndo: onUndo,
                          boardKeysInInput: splits,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            if (bannerPlayerName != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: TurnBanner(
                  key: ValueKey(game.visitsPlayed),
                  playerName: bannerPlayerName,
                  onDone: () => setState(() => _bannerPlayerName = null),
                ),
              ),
          ],
        );
      },
    );

    return PopScope(
      // Back during a game cancels it rather than leaving it behind.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _scaffold(launcher, gameBody),
    );
  }

  /// Scoreboard / board for [game]. Cricket board keys stay on the board
  /// only when [boardKeysOnBoard] is true (portrait phone); otherwise the
  /// marks fill the pane and keys sit in the input.
  Widget _statePane(
    Game game, {
    required bool keyboardHidden,
    required bool boardKeysOnBoard,
  }) => switch (game) {
    final X01Game game => Scoreboard(
      game: game,
      match: controller.state.match,
      showCheckout: _settings.checkoutHints,
    ),
    final CricketGame game => CricketBoard(
      game: game,
      showKeys:
          boardKeysOnBoard &&
          game.config.input == CricketInput.board &&
          !keyboardHidden,
      onDart: game.isFinished || game.visitIsOver || keyboardHidden
          ? null
          : _throwDart,
    ),
    final ShanghaiGame game => ShanghaiBoard(game: game),
    final KillerGame game => KillerBoard(game: game),
    final HalveItGame game => HalveItBoard(game: game),
    final GolfGame game => GolfBoard(game: game),
    final AroundTheClockGame game => AroundTheClockBoard(game: game),
    final Bobs27Game game => Bobs27Board(game: game),
    final CountUpGame game => CountUpBoard(game: game),
    final BaseballGame game => BaseballBoard(game: game),
    final HitAndBeatGame game => HitAndBeatBoard(game: game),
    final PowersOfTwoGame game => PowersOfTwoBoard(game: game),
    final BeerTapGame game => BeerTapBoard(game: game),
    final CombatGame game => CombatBoard(game: game),
    final RadarGame game => RadarBoard(game: game),
    final MinigolfGame game => MinigolfBoard(game: game),
    final FootballGame game => FootballBoard(game: game),
    final WarlordGame game => WarlordBoard(game: game),
    final HorsesGame game => HorsesBoard(game: game),
  };

  Widget _inputPane(
    BuildContext context,
    Game game, {
    required VoidCallback? onUndo,
    required bool boardKeysInInput,
  }) {
    if (game.isFinished) {
      return _GameOverPanel(
        session: controller.state,
        // A screen only shows the result; and the session is
        // ended by the device that keeps it.
        onRematch: _isScreenOnly ? null : controller.rematch,
        onUndo: _isScreenOnly ? null : _undo,
        onChangeSetup: widget.onChangeSetup,
        onEnd: _isGuest ? null : () => _endSession(context),
      );
    }
    return switch (game) {
      _ when game.thrower.isBot => InputPane(
        onUndo: onUndo,
        children: [
          Padding(
            padding: const EdgeInsets.all(DartsSpace.lg),
            child: Text(
              context.l10n.gameBotPlaying(game.thrower.name),
              key: const Key('bot-playing'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ],
      ),
      final KillerGame game when game.phase == KillerPhase.assigning =>
        KillerAssignInput(
          key: ValueKey('assign-${game.activeIndex}'),
          taken: game.takenNumbers,
          onAssign: controller.assignNumber,
          onUndo: onUndo,
        ),
      final KillerGame game => KillerPlayInput(
        key: ValueKey(game.visitsPlayed),
        dartsInVisit: game.dartsInVisit,
        onDart: _throwDart,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
      final CountUpGame game => VisitInput(
        key: ValueKey(game.visitsPlayed),
        allowTarget: _settings.boardEntry,
        entry: _entry[GameKind.countUp] ?? VisitEntry.keypad,
        onEntryChanged: (entry) =>
            setState(() => _entry[GameKind.countUp] = entry),
        onSubmit: (score) => _submitTotal(context, score),
        onDart: _throwDart,
        dartsInVisit: game.dartsInVisit,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
      final HitAndBeatGame game => _totalOrDarts(game),
      final PowersOfTwoGame game => _totalOrDarts(game),
      final CombatGame game when game.phase == CombatPhase.assigning =>
        KillerAssignInput(
          key: ValueKey('assign-${game.activeIndex}'),
          taken: game.takenNumbers,
          onAssign: controller.assignNumber,
          onUndo: onUndo,
        ),
      final WarlordGame game when game.phase == WarlordPhase.assigning =>
        KillerAssignInput(
          key: ValueKey('assign-${game.activeIndex}'),
          taken: game.owners.keys.toSet(),
          onAssign: controller.assignNumber,
          onUndo: onUndo,
        ),
      CombatGame() ||
      BeerTapGame() ||
      RadarGame() ||
      MinigolfGame() ||
      FootballGame() ||
      WarlordGame() ||
      HorsesGame() => VisitInput(
        visitIsOver: game.visitIsOver,
        key: ValueKey(game.visitsPlayed),
        allowTarget: _settings.boardEntry,
        onDart: _throwDart,
        dartsInVisit: game.dartsInVisit,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
      final HalveItGame game => _dartKeys(
        game,
        halveItKeys(game.currentTarget, context.l10n),
      ),
      final GolfGame game => _dartKeys(game, ringKeys(game.currentHole)),
      final AroundTheClockGame game => _dartKeys(
        game,
        aroundTheClockKeys(game, context.l10n),
      ),
      final Bobs27Game game => _dartKeys(game, bobs27Keys(game)),
      final BaseballGame game => _dartKeys(game, ringKeys(game.inning)),
      final ShanghaiGame game => ShanghaiInput(
        key: ValueKey(game.visitsPlayed),
        number: game.currentNumber,
        dartsInVisit: game.dartsInVisit,
        onDart: _throwDart,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
      final X01Game game => VisitInput(
        key: ValueKey(game.visitsPlayed),
        allowTarget: _settings.boardEntry,
        entry:
            _entry[GameKind.x01] ??
            switch (_settings.x01Entry) {
              X01Entry.total => VisitEntry.total,
              X01Entry.darts => VisitEntry.keypad,
            },
        onEntryChanged: (entry) => setState(() => _entry[GameKind.x01] = entry),
        onSubmit: (score) => _submit(context, game, score),
        onDart: _throwDart,
        dartsInVisit: game.dartsInVisit,
        visitIsOver: game.visitIsOver,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
      final CricketGame game when game.config.input == CricketInput.board =>
        CricketBoardInput(
          game: game,
          showKeys: boardKeysInInput,
          dartsInVisit: game.dartsInVisit,
          onDart: _throwDart,
          onEndVisit: controller.endVisit,
          onUndo: onUndo,
        ),
      CricketGame() => VisitInput(
        key: ValueKey(game.visitsPlayed),
        allowTarget: _settings.boardEntry,
        entry: _entry[GameKind.cricket] ?? VisitEntry.keypad,
        onEntryChanged: (entry) =>
            setState(() => _entry[GameKind.cricket] = entry),
        onSubmit: null,
        onDart: _throwDart,
        dartsInVisit: game.dartsInVisit,
        onEndVisit: controller.endVisit,
        onUndo: onUndo,
      ),
    };
  }

  Widget _scaffold(SessionLauncher? launcher, Widget gameBody) {
    return Scaffold(
      body: SafeArea(
        child: launcher == null
            ? gameBody
            : ListenableBuilder(
                listenable: launcher,
                builder: (context, _) => Column(
                  children: [
                    if (launcher.persistFailure != null)
                      const PersistFailureBanner(),
                    Expanded(child: gameBody),
                  ],
                ),
              ),
      ),
    );
  }

  /// Back: between games, leaves to the menu, the session staying open.
  /// During a game, cancels it — after asking, if anything was entered —
  /// and reopens the setup it was started with.
  Future<void> _onBack() async {
    final game = controller.state.game;
    final onCancelGame = widget.onCancelGame;
    if (game == null ||
        game.isFinished ||
        controller.state.isEnded ||
        onCancelGame == null) {
      Navigator.of(context).pop();
      return;
    }
    if (_cancelling) return;
    _cancelling = true;
    try {
      // Always asked: the setting governs only ending the session.
      if (controller.canUndo) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(context.l10n.gameCancelTitle),
            content: Text(context.l10n.gameCancelBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(context.l10n.gameCancelKeep),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(context.l10n.gameCancelConfirm),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
      }
      final cancelled = (players: game.players, config: game.config);
      controller.cancelGame();
      final started = await onCancelGame(cancelled);
      // Backing out of the setup too: nothing is left to play here.
      if (!started && mounted) Navigator.of(context).pop();
    } finally {
      _cancelling = false;
    }
  }

  Future<void> _endSession(BuildContext context) async {
    final confirmed =
        !_settings.confirmGameEnd ||
        await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(context.l10n.gameEndSessionTitle),
                content: Text(context.l10n.gameEndSessionBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(context.l10n.gameEndSessionKeep),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(context.l10n.gameEndSessionConfirm),
                  ),
                ],
              ),
            ) ==
            true;
    if (!confirmed || !context.mounted) return;
    _leaving = true;
    controller.endSession();
    Navigator.of(context).pop();
  }

  /// The input of a game thrown at one target at a time.
  Widget _dartKeys(Game game, List<DartKey> keys) => DartKeysInput(
    key: ValueKey(game.visitsPlayed),
    keys: keys,
    dartsInVisit: game.dartsInVisit,
    onDart: _throwDart,
    onEndVisit: controller.endVisit,
    onUndo: controller.canUndo ? _undo : null,
  );

  /// The visit of a game scored on its total: entered as a total, or dart
  /// by dart, the way the players left the last one.
  Widget _totalOrDarts(Game game) => VisitInput(
    key: ValueKey(game.visitsPlayed),
    allowTarget: _settings.boardEntry,
    entry: _entry[game.config.kind] ?? VisitEntry.total,
    onEntryChanged: (entry) => setState(() => _entry[game.config.kind] = entry),
    onSubmit: (score) => _submitTotal(context, score),
    onDart: _throwDart,
    dartsInVisit: game.dartsInVisit,
    onEndVisit: controller.endVisit,
    onUndo: controller.canUndo ? _undo : null,
  );

  /// A visit total of a game without checkouts.
  void _submitTotal(BuildContext context, int score) {
    _buzz();
    _reportIfRejected(context, controller.submitVisitTotal(score), score);
  }

  void _reportIfRejected(
    BuildContext context,
    CommandResult result,
    int score,
  ) {
    if (result is! Rejected || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.l10n.gameInvalidScore(score))),
      );
  }

  /// A visit total of an X01 game. A total does not say everything the
  /// rules may need: the players are asked the rest, and dismissing a
  /// question drops the entry.
  Future<void> _submit(BuildContext context, X01Game game, int score) async {
    _buzz();
    var entry = X01TotalEntry(game, score);
    for (
      var question = entry.question;
      question != null;
      question = entry.question
    ) {
      final X01TotalEntry? answered;
      switch (question) {
        case FinishingDartQuestion(:final outRule):
          final finished = await _askFinishingDart(context, outRule);
          answered = finished == null ? null : entry.finishingDart(finished);
        case CheckoutDartsQuestion(:final options):
          final darts = await _askCheckoutDarts(context, options);
          answered = darts == null ? null : entry.checkoutIn(darts);
        case DoubleDartsQuestion(:final options):
          final darts = await _askDoubleDarts(context, options);
          answered = darts == null ? null : entry.atDouble(darts);
      }
      if (answered == null || !context.mounted) return;
      entry = answered;
    }
    final result = entry.submitTo(controller.submitVisitTotal);
    if (context.mounted) _reportIfRejected(context, result, score);
  }
}

/// Asks whether the dart that brought the remaining to 0 was one the
/// [outRule] finishes on; null if dismissed.
Future<bool?> _askFinishingDart(BuildContext context, OutRule outRule) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('finishing-dart-dialog'),
      title: Text(switch (outRule) {
        OutRule.master => context.l10n.gameFinishingMasterTitle,
        _ => context.l10n.gameFinishingDoubleTitle,
      }),
      content: Text(context.l10n.gameFinishingBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.gameFinishingNo),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.commonYes),
        ),
      ],
    ),
  );
}

/// Asks how many darts of the visit were thrown at a finish; null if
/// dismissed.
Future<int?> _askDoubleDarts(BuildContext context, List<int> counts) {
  return showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('double-darts-dialog'),
      title: Text(context.l10n.gameDoubleDartsTitle),
      actions: [
        for (final count in counts)
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(count),
            child: Text('$count'),
          ),
      ],
    ),
  );
}

/// Who of which team is at the oche, for as long as it is their visit.
class _ThrowerBanner extends StatelessWidget {
  const _ThrowerBanner({required this.team, required this.thrower});

  final Player team;
  final Player thrower;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<DartsTokens>()!;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      key: const Key('thrower-banner'),
      width: double.infinity,
      color: tokens.activePlayer,
      padding: const EdgeInsets.symmetric(
        horizontal: DartsSpace.lg,
        vertical: DartsSpace.sm,
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.l10n.gameThrows(thrower.name),
              style: TextStyle(
                fontSize: tokens.playerNameFontSize,
                color: tokens.onActivePlayer,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.l10n.gameTeam(team.name),
              style: textTheme.titleLarge?.copyWith(
                color: tokens.onActivePlayer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks how many darts the checkout took; null if dismissed.
Future<int?> _askCheckoutDarts(BuildContext context, List<int> options) {
  return showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.gameCheckoutDartsTitle),
      actions: [
        for (final darts in options)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(darts),
            child: Text('$darts'),
          ),
      ],
    ),
  );
}

/// End of a game: the winner, everyone's averages, and what comes next.
class _GameOverPanel extends StatelessWidget {
  const _GameOverPanel({
    required this.session,
    required this.onRematch,
    required this.onUndo,
    required this.onEnd,
    this.onChangeSetup,
  });

  final SessionState session;

  /// What comes next; each one is left out where it is not offered.
  final VoidCallback? onRematch;

  /// Reopens the game by taking back the checkout.
  final VoidCallback? onUndo;
  final Future<void> Function()? onChangeSetup;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final game = session.game!;
    final match = session.match;
    final matchIsOpen = match != null && match.winner == null;
    final l10n = context.l10n;
    final winner = game.winner!;
    final winners = winnersOf(game);
    final onChangeSetup = this.onChangeSetup;
    final onRematch = this.onRematch;
    final onUndo = this.onUndo;
    final onEnd = this.onEnd;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(DartsSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // A team of several wins in the plural.
            Text(switch (match) {
              _ when winners.length > 1 => l10n.gameTie,
              null => l10n.gameWinsGame(winner.name, winner.throwers.length),
              MatchScore(winner: null) => l10n.gameWinsLeg(
                winner.name,
                winner.throwers.length,
              ),
              MatchScore() => l10n.gameWinsMatch(
                winner.name,
                winner.throwers.length,
              ),
            }, style: textTheme.headlineMedium),
            if (winners.length > 1) ...[
              const SizedBox(height: DartsSpace.xs),
              Text(
                l10n.gameTieShared(winners.map((w) => w.name).join(', ')),
                key: const Key('game-tie'),
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
            ],
            if (match != null) ...[
              const SizedBox(height: DartsSpace.xs),
              Text(
                matchScoreLine(match, session.matchPlayers, l10n),
                key: const Key('match-score'),
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
            ],
            if (gameLengthLabel(game, l10n) case final length?) ...[
              const SizedBox(height: DartsSpace.xs),
              Text(
                length,
                key: const Key('game-length'),
                style: textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: DartsSpace.sm),
            StatsTableView(
              key: const Key('game-averages'),
              stats: gameOverStats(session, l10n),
            ),
            if (onRematch != null) ...[
              const SizedBox(height: DartsSpace.lg),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: onRematch,
                  icon: const Icon(Icons.replay),
                  // The text theme's colour is the surface's: on a filled
                  // button it would be light on light.
                  label: Text(
                    matchIsOpen ? l10n.gameNextLeg : l10n.gameRematch,
                    style: textTheme.titleLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: DartsSpace.sm),
            if (onChangeSetup != null)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('game-another'),
                  onPressed: onChangeSetup,
                  icon: const Icon(Icons.apps),
                  label: Text(l10n.gameNextGame),
                ),
              ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: DartsSpace.sm,
              children: [
                if (onUndo != null)
                  TextButton.icon(
                    onPressed: onUndo,
                    icon: const Icon(Icons.undo),
                    label: Text(switch (game) {
                      X01Game() => l10n.gameUndoCheckout,
                      _ => l10n.gameUndoLastEntry,
                    }),
                  ),
                if (onEnd != null)
                  TextButton.icon(
                    onPressed: onEnd,
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(l10n.gameEndSession),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
