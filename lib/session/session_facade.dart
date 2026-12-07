import 'dart:math';

import 'commands.dart';
import 'dart.dart';
import 'events.dart';
import 'fold.dart';
import 'journal.dart';
import 'player.dart';
import 'state.dart';
import 'game_config.dart';
import 'game_start.dart';
import 'x01_rules.dart';

/// Single entry point to the session domain.
///
/// Commands are validated against the current state; accepted ones are
/// appended to the [SessionJournal] and folded into a new [state].
class Session {
  /// [random] draws what a game leaves to chance when it starts (see
  /// [GameConfig.drawn]); the draw is stored with the game.
  Session(this._journal, {Random? random})
    : _random = random ?? Random(),
      _state = foldEvents(_journal.events);

  final SessionJournal _journal;
  final Random _random;
  SessionState _state;

  SessionState get state => _state;

  /// The journal's events, oldest first.
  List<SessionEvent> get events => _journal.events;

  /// Makes the journal what another device sharing the session says it
  /// is: its first [keep] events, then [tail]. Refused, the journal
  /// untouched, when that is not a journal the state can be read off.
  CommandResult rewrite(int keep, List<SessionEvent> tail) {
    final events = _journal.events;
    if (keep < 0 || keep > events.length) {
      return Rejected('No $keep events to keep');
    }
    final SessionState state;
    try {
      state = foldEvents([...events.take(keep), ...tail]);
    } catch (error) {
      // Whatever the fold trips on: the other device sent nonsense.
      return Rejected('Not a journal: $error');
    }
    for (var i = events.length; i > keep; i--) {
      _journal.removeLast();
    }
    tail.forEach(_journal.append);
    _state = state;
    return const Accepted();
  }

  /// Starts a game with [players] in throwing order: the first game of the
  /// session, or the next one with players added, removed or reordered.
  CommandResult startGame(
    List<Player> players, {
    GameConfig config = const X01Config(),
  }) {
    if (_state.isEnded) return const Rejected('The session is over');
    config = config.drawn(_random);
    switch (startProblem(players, config)) {
      case null:
        break;
      case StartProblem.noPlayers:
        return const Rejected('A game needs players');
      case StartProblem.tooManyPlayers:
        return const Rejected('At most $maxPlayers players');
      case StartProblem.tooFewPlayers:
        return Rejected(
          'These rules need at least ${config.minPlayers} players',
        );
      case StartProblem.samePlayerTwice:
        return const Rejected('A player cannot play twice in a game');
      case StartProblem.invalidRules:
        return const Rejected('These rules cannot be played');
      case StartProblem.botCannotPlay:
        return const Rejected(
          'A virtual opponent only plays games entered as totals',
        );
    }
    final game = _state.game;
    if (game != null && !game.isFinished) {
      return const Rejected('A game is already in progress');
    }
    return _record(
      GameStarted(players: List.unmodifiable(players), config: config),
    );
  }

  /// Starts the next game with the same players, whoever started the last
  /// one now throwing last; with the same rules unless [config] is given.
  CommandResult rematch({GameConfig? config}) {
    final game = _state.game;
    if (game == null) return const Rejected('No game to play again');
    if (!game.isFinished) return const Rejected('The game is not over');
    return startGame(game.rematchOrder, config: config ?? game.config.undrawn);
  }

  /// Drops the game in progress, with everything entered in it, as if it
  /// had never started. A finished game stays: it was played.
  CommandResult cancelGame() {
    final game = _state.game;
    if (game == null || game.isFinished || _state.isEnded) {
      return _notInProgress(game);
    }
    while (_journal.events.last is! GameStarted) {
      _journal.removeLast();
    }
    _journal.removeLast();
    _state = foldEvents(_journal.events);
    return const Accepted();
  }

  /// Ends the session: normally between two games; a game in progress, if
  /// the session is abandoned, stays unfinished.
  CommandResult endSession() {
    if (_state.isEnded) return const Rejected('The session is already over');
    return _record(const SessionEnded());
  }

  /// Submits a visit by its total. When it brings the remaining score to
  /// exactly 0, [dartsAtCheckout] must say how many darts it took (one of
  /// [X01Game.checkoutDartOptions]); otherwise it must be omitted. Only
  /// games whose config [GameConfig.takesTotals] take them. [dartsAtDouble] says
  /// how many darts of an X01 visit were thrown at a finish.
  /// [missedFinish] says the total equals the remaining score but its last
  /// dart was not one the out rule finishes on: the visit busts.
  CommandResult submitVisitTotal(
    int score, {
    int? dartsAtCheckout,
    int? dartsAtDouble,
    bool missedFinish = false,
  }) {
    final current = _state.game;
    if (current == null || current.isFinished || _state.isEnded) {
      return _notInProgress(current);
    }
    if (current is CountUpGame ||
        current is HitAndBeatGame ||
        current is PowersOfTwoGame) {
      if (current.dartsInVisit.isNotEmpty) {
        return const Rejected('This visit is being entered dart by dart');
      }
      if (dartsAtCheckout != null) {
        return const Rejected('A dart count is only given on a checkout');
      }
      if (!isPossibleVisitTotal(score)) {
        return Rejected('$score cannot be scored with three darts');
      }
      return _record(VisitTotalSubmitted(score));
    }
    if (current is! X01Game) {
      return const Rejected('This game is entered dart by dart');
    }
    final game = current;
    if (game.dartsInVisit.isNotEmpty) {
      return const Rejected('This visit is being entered dart by dart');
    }
    if (!isPossibleVisitTotal(score)) {
      return Rejected('$score cannot be scored with three darts');
    }
    if (missedFinish) {
      if (score != game.activeScore.remaining ||
          game.config.outRule == OutRule.straight) {
        return const Rejected(
          'Only a total that reaches 0 can miss its finish',
        );
      }
      return _record(VisitTotalSubmitted(score, isBust: true));
    }
    if (score != game.activeScore.remaining) {
      if (dartsAtCheckout != null) {
        return const Rejected('A dart count is only given on a checkout');
      }
      if (dartsAtDouble != null &&
          (dartsAtDouble < 0 || dartsAtDouble > dartsPerVisit)) {
        return Rejected('$dartsAtDouble darts cannot be thrown at a double');
      }
      return _record(VisitTotalSubmitted(score, dartsAtDouble: dartsAtDouble));
    }
    // From here the visit would bring the remaining score to exactly 0.
    final options = game.checkoutDartOptions(score);
    if (options.isEmpty) return Rejected('$score cannot be checked out');
    if (dartsAtCheckout == null) {
      return const Rejected('A checkout needs its dart count');
    }
    if (!options.contains(dartsAtCheckout)) {
      return Rejected('$score cannot be checked out in $dartsAtCheckout');
    }
    if (dartsAtDouble != null &&
        (dartsAtDouble < 1 || dartsAtDouble > dartsAtCheckout)) {
      return Rejected(
        'A checkout in $dartsAtCheckout cannot take $dartsAtDouble at a double',
      );
    }
    return _record(
      VisitTotalSubmitted(
        score,
        darts: dartsAtCheckout,
        dartsAtDouble: dartsAtDouble,
      ),
    );
  }

  /// Enters the next dart of the active player's visit. A dart that wins
  /// the game ends it; otherwise the visit stays open, even after its
  /// last dart, until [endVisit].
  CommandResult throwDart(Dart dart) {
    final game = _state.game;
    if (game == null || game.isFinished || _state.isEnded) {
      return _notInProgress(game);
    }
    if (_assigning(game)) {
      return const Rejected('Assign numbers before throwing');
    }
    if (!dart.isValid) return Rejected('No such dart: $dart');
    if (game.visitIsOver) return const Rejected('End the visit first');
    return _record(DartThrown(dart));
  }

  /// Ends the active player's visit and passes the turn, the darts not
  /// thrown counting as misses. One [undo] takes it back whole.
  CommandResult endVisit() {
    final game = _state.game;
    if (game == null || game.isFinished || _state.isEnded) {
      return _notInProgress(game);
    }
    if (_assigning(game)) {
      return const Rejected('Assign numbers before throwing');
    }
    return _record(const VisitEnded());
  }

  /// Whether [game] waits for its players to claim their numbers.
  static bool _assigning(Game game) => switch (game) {
    KillerGame(:final phase) => phase != KillerPhase.playing,
    CombatGame(:final phase) => phase != CombatPhase.playing,
    WarlordGame(:final phase) => phase != WarlordPhase.playing,
    _ => false,
  };

  /// Claims [sector] (1–20) for the active player while Killer or Combat
  /// players claim their numbers.
  CommandResult assignNumber(int sector) {
    final game = _state.game;
    if (game == null || game.isFinished || _state.isEnded) {
      return _notInProgress(game);
    }
    final Set<int> taken;
    switch (game) {
      case KillerGame(:final phase, :final takenNumbers)
          when phase == KillerPhase.assigning:
        taken = takenNumbers;
      case CombatGame(:final phase, :final takenNumbers)
          when phase == CombatPhase.assigning:
        taken = takenNumbers;
      case WarlordGame(:final phase, :final owners)
          when phase == WarlordPhase.assigning:
        taken = owners.keys.toSet();
      case KillerGame() || CombatGame() || WarlordGame():
        return const Rejected('Numbers are already assigned');
      default:
        return const Rejected('Only Killer, Combat and Warlord assign numbers');
    }
    if (sector < 1 || sector > 20) {
      return Rejected('No such sector: $sector');
    }
    if (taken.contains(sector)) {
      return const Rejected('That number is already taken');
    }
    return _record(NumberAssigned(sector));
  }

  /// Whether there is an input of the current game to take back.
  bool get canUndo => switch (_journal.events.lastOrNull) {
    VisitTotalSubmitted() ||
    DartThrown() ||
    VisitEnded() ||
    NumberAssigned() => true,
    GameStarted() || SessionEnded() || null => false,
  };

  /// Takes back the latest input, even after the game was won.
  CommandResult undo() {
    if (!canUndo) return const Rejected('Nothing to undo');
    _journal.removeLast();
    _state = foldEvents(_journal.events);
    return const Accepted();
  }

  /// Why no input can be entered into [game]: missing, finished, or left
  /// unfinished by an abandoned session.
  Rejected _notInProgress(Game? game) => switch (game) {
    null => const Rejected('No game in progress'),
    _ when _state.isEnded => const Rejected('The session is over'),
    _ => const Rejected('The game is over'),
  };

  CommandResult _record(SessionEvent event) {
    _journal.append(event);
    _state = applyEvent(_state, event);
    return const Accepted();
  }
}
