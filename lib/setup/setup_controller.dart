import 'dart:math';

import 'package:flutter/foundation.dart';

import '../session/session.dart';
import '../settings/app_settings.dart';

/// Why a setup cannot start.
enum SetupProblem {
  /// One of the teams asked for has nobody in it.
  emptyTeam,

  /// A virtual opponent only plays games entered as totals.
  botCannotPlay,

  /// Fewer sides than the game asks for: players, or teams once they
  /// are in teams.
  tooFewSides,

  /// More sides than the game takes: Football is played by two.
  tooManySides,

  /// Anything else the session would refuse.
  refused,
}

/// State of the session setup screen, over the player catalog.
class SetupController extends ChangeNotifier {
  /// A blank setup, or one starting from the players and rules of [from].
  ///
  /// [ownPlayerId] is the signed-in person's player: listed first, and
  /// picked first when the setup opens if [pickOwnPlayer] (a new
  /// session; the next game of one keeps who was playing).
  SetupController(
    this._catalog, {
    GameSetup? from,
    this.ownPlayerId,
    bool pickOwnPlayer = true,
    AppSettings? settings,
    this.lastPlayed = const {},
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _ownOffered = !pickOwnPlayer,
       _configs = {
         for (final kind in GameKind.values) kind: defaultConfigOf(kind),
         // The rules a new game opens on are the ones set in the settings;
         // those of [from] come after and win.
         if (settings != null) ...{
           GameKind.x01: X01Config(
             startScore: settings.x01StartScore,
             outRule: settings.x01OutRule,
           ),
           GameKind.cricket: CricketConfig(input: settings.cricketEntry),
         },
       },
       _picked = [
         // Teams open on their members: they are put back together on the
         // way out.
         for (final side in from?.players ?? const <Player>[])
           if (side.isTeam) ...side.members else side,
       ],
       _kind =
           from?.config.kind ?? settings?.visibleGames.first ?? GameKind.x01,
       _settings = settings,
       _prefilledKind = from?.config.kind {
    if (from == null) return;
    _configs[from.config.kind] = from.config;
    if (!from.players.any((side) => side.isTeam)) return;
    _teamCount = from.players.length;
    for (final (team, side) in from.players.indexed) {
      for (final member in side.throwers) {
        _teamOf[member.id] = team;
      }
    }
  }

  final PlayerCatalog _catalog;
  final DateTime Function() _clock;

  /// When each person last played, by player id: what "recent" is
  /// counted over.
  final Map<String, DateTime> lastPlayed;
  final AppSettings? _settings;

  /// The game of the setup this one starts from, if any: offered even
  /// when hidden, so a rematch can be set up again.
  final GameKind? _prefilledKind;

  /// The signed-in person's player, if any.
  final String? ownPlayerId;

  /// Whether the own player was already picked once: unpicking it
  /// sticks.
  bool _ownOffered;

  /// Whether [player] is the signed-in person's player.
  bool isOwn(Player player) => player.id == ownPlayerId;

  /// The catalog's players, the own player first.
  Future<List<Player>> _active() async {
    final players = await _catalog.active();
    return [...players.where(isOwn), ...players.where((p) => !isOwn(p))];
  }

  List<Player> _players = const [];
  bool _disposed = false;
  bool _loading = true;
  bool _loadFailed = false;
  final List<Player> _picked;
  GameKind _kind;

  /// Teams asked for; 0 when everyone plays for themselves.
  int _teamCount = 0;

  /// Team of each picked player, by player id, from 0.
  final Map<String, int> _teamOf = {};

  /// The rules last chosen for each game, so switching games and back
  /// loses nothing.
  final Map<GameKind, GameConfig> _configs;

  /// Players of the catalog, by name.
  List<Player> get players => _players;

  /// How long ago someone played to be "recent".
  static const recentDays = 30;

  /// From how many players the others can be searched.
  static const searchFrom = 8;

  /// The signed-in person's own player, if the catalog has it.
  Player? get own => _players.where(isOwn).firstOrNull;

  /// Account friends, by name; not the own player.
  List<Player> get friends => [
    for (final player in _players)
      if (player.isFriend && !isOwn(player)) player,
  ];

  /// Players who played in the last [recentDays] days, newest first; not
  /// the own player nor the friends.
  List<Player> get recent {
    final since = _clock().subtract(const Duration(days: recentDays));
    final at = <String, DateTime>{};
    for (final player in _players) {
      final last = lastPlayed[player.id];
      if (last != null && !last.isBefore(since)) at[player.id] = last;
    }
    return [
      for (final player in _players)
        if (at.containsKey(player.id) && !isOwn(player) && !player.isFriend)
          player,
    ]..sort((a, b) => at[b.id]!.compareTo(at[a.id]!));
  }

  /// Everyone else, by name.
  List<Player> get others {
    final shown = {
      for (final p in [...friends, ...recent]) p.id,
    };
    return [
      for (final player in _players)
        if (!isOwn(player) && !shown.contains(player.id)) player,
    ];
  }

  /// Whether the others can be searched.
  bool get searchable => _players.length >= searchFrom;

  /// The [others] whose name holds [query], ignoring case and accents; all
  /// of them for a blank query.
  List<Player> othersMatching(String query) {
    final wanted = _fold(query.trim());
    return [
      for (final player in others)
        if (_fold(player.name).contains(wanted)) player,
    ];
  }

  /// True until the first [load] finishes.
  bool get loading => _loading;

  /// Set when [load] fails; cleared on the next successful load.
  bool get loadFailed => _loadFailed;

  /// Players picked for the game, in throwing order.
  List<Player> get picked => List.unmodifiable(_picked);

  /// The games the setup offers: those shown in the settings, and the game
  /// this setup started from, whatever the settings say.
  List<GameKind> get offeredKinds => [
    for (final kind in GameKind.values)
      if (kind == _prefilledKind || (_settings?.isGameVisible(kind) ?? true))
        kind,
  ];

  /// The game picked.
  GameKind get kind => _kind;

  set kind(GameKind value) {
    _kind = value;
    notifyListeners();
  }

  /// The rules last chosen for [kind].
  GameConfig configOf(GameKind kind) => _configs[kind]!;

  /// The rules of the game picked. Setting rules picks their game.
  GameConfig get config => _configs[_kind]!;

  set config(GameConfig value) {
    _configs[value.kind] = value;
    _kind = value.kind;
    notifyListeners();
  }

  /// Teams asked for; 0 when everyone plays for themselves — as two
  /// players always do: they are two sides already.
  int get teamCount => _picked.length > 2 ? _teamCount : 0;

  /// Asks for [value] teams and deals the picked players out in turn;
  /// they then choose who is with whom through [assign].
  set teamCount(int value) {
    _teamCount = value;
    _teamOf.clear();
    for (final (i, player) in _picked.indexed) {
      if (value > 0) _teamOf[player.id] = i % value;
    }
    notifyListeners();
  }

  /// The team [player] is in, from 0.
  int teamOf(Player player) => _teamOf[player.id] ?? 0;

  /// Puts [player] in [team].
  void assign(Player player, int team) {
    _teamOf[player.id] = team;
    notifyListeners();
  }

  /// Members of each team asked for, in throwing order.
  List<List<Player>> get _teams => [
    for (var team = 0; team < teamCount; team++)
      [
        for (final player in _picked)
          if (teamOf(player) == team) player,
      ],
  ];

  /// Who holds a score in the game: the picked players, or their teams.
  /// Someone alone in a team is just themselves.
  List<Player> get sides => teamCount == 0
      ? picked
      : [
          for (final members in _teams)
            if (members.length == 1)
              members.single
            else if (members.isNotEmpty)
              Player.team(members),
        ];

  /// What keeps the game from starting; null when nothing does. Teams
  /// are the setup's own business; the rest is what the session says of
  /// the sides.
  SetupProblem? get problem => problemFor(_kind);

  /// What keeps the sides from playing [kind], with the rules last chosen
  /// for it; null when nothing does.
  SetupProblem? problemFor(GameKind kind) {
    if (_teams.any((members) => members.isEmpty)) return SetupProblem.emptyTeam;
    return switch (startProblem(sides, _configs[kind]!)) {
      null => null,
      StartProblem.botCannotPlay => SetupProblem.botCannotPlay,
      StartProblem.noPlayers ||
      StartProblem.tooFewPlayers => SetupProblem.tooFewSides,
      StartProblem.tooManyPlayers => SetupProblem.tooManySides,
      StartProblem.samePlayerTwice ||
      StartProblem.invalidRules => SetupProblem.refused,
    };
  }

  bool get canStart => problem == null;

  /// What keeps the players step from going on to the games: nobody
  /// picked, or a team with nobody in it. Null when it can.
  SetupProblem? get playersProblem {
    if (_teams.any((members) => members.isEmpty)) return SetupProblem.emptyTeam;
    return sides.isEmpty ? SetupProblem.tooFewSides : null;
  }

  /// The games [pickRandom] draws from: those shown in the settings.
  List<GameKind> get _randomKinds => _settings?.visibleGames ?? GameKind.values;

  /// Whether [pickRandom] has a game the sides can play to pick.
  bool get canPickRandom {
    if (sides.isEmpty) return false;
    try {
      randomGameConfig(Random(0), sides, kinds: _randomKinds);
      return true;
    } on StateError {
      return false;
    }
  }

  /// Picks a game the sides can play, with random rules, as the setup
  /// would have them chosen by hand. Only the games shown in the settings
  /// are drawn.
  void pickRandom([Random? random]) {
    if (!canPickRandom) return;
    config = randomGameConfig(random ?? Random(), sides, kinds: _randomKinds);
  }

  GameSetup get result => (players: sides, config: config);

  Future<void> load() async {
    _loading = true;
    _loadFailed = false;
    _notify();
    try {
      _players = await _active();
      // A prefilled setup may carry names changed since, or players
      // removed since: take the catalog's word for both.
      final current = {for (final player in _players) player.id: player};
      final stillThere = [
        for (final picked in _picked)
          // A virtual opponent is in no catalog.
          if (picked.isBot) picked else ?current[picked.id],
      ];
      _picked
        ..clear()
        ..addAll(stillThere);
      final own = _players.where(isOwn).firstOrNull;
      if (!_ownOffered && own != null && !isPicked(own)) {
        if (_picked.length < maxPlayers) _picked.insert(0, own);
      }
      _ownOffered = true;
    } catch (_) {
      _loadFailed = true;
    }
    _loading = false;
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// The screen may close while the catalog is still answering.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  bool isPicked(Player player) => _picked.any((p) => p.id == player.id);

  bool canPick(Player player) =>
      isPicked(player) || _picked.length < maxPlayers;

  /// Picks [player] last in the throwing order, or unpicks them.
  void toggle(Player player) {
    if (isPicked(player)) {
      _picked.removeWhere((p) => p.id == player.id);
      _teamOf.remove(player.id);
    } else if (canPick(player)) {
      _pick(player);
    } else {
      return;
    }
    notifyListeners();
  }

  /// Picks [player] last; with teams, into the one with the fewest
  /// players.
  void _pick(Player player) {
    if (_teamCount > 0) {
      // Counted over the teams asked for, not over [teamCount]: two
      // players left are no teams, yet the third one picked makes them
      // teams again.
      final sizes = List.filled(_teamCount, 0);
      for (final picked in _picked) {
        sizes[teamOf(picked)]++;
      }
      var smallest = 0;
      for (var team = 1; team < sizes.length; team++) {
        if (sizes[team] < sizes[smallest]) smallest = team;
      }
      _teamOf[player.id] = smallest;
    }
    _picked.add(player);
  }

  /// Moves the picked player at [from] to [to] (indices before the move).
  void reorder(int from, int to) {
    _picked.insert(to, _picked.removeAt(from));
    notifyListeners();
  }

  /// Adds a player to the catalog and picks them; returns why not, if not.
  Future<PlayerNameProblem?> addPlayer(String name) async {
    final problem = await _catalog.nameProblem(name);
    if (problem != null) return problem;
    final Player player;
    try {
      player = await _catalog.add(name);
    } on ArgumentError {
      // Someone took the name between the check and the add.
      return PlayerNameProblem.taken;
    }
    _players = await _active();
    if (canPick(player)) _pick(player);
    _notify();
    return null;
  }

  Future<PlayerNameProblem?> renamePlayer(Player player, String name) async {
    final problem = await _catalog.nameProblem(name, renaming: player);
    if (problem != null) return problem;
    try {
      await _catalog.rename(player, name);
    } on ArgumentError {
      return PlayerNameProblem.taken;
    }
    _players = await _active();
    final renamed = _players.where((p) => p.id == player.id).firstOrNull;
    final index = _picked.indexWhere((p) => p.id == player.id);
    if (renamed != null && index != -1) _picked[index] = renamed;
    _notify();
    return null;
  }

  /// Gives [player] the avatar of icon id [icon] and colour id [color].
  Future<void> setAvatar(
    Player player, {
    required String icon,
    required String color,
  }) async {
    await _catalog.setAvatar(player, icon: icon, color: color);
    _players = await _active();
    final changed = _players.where((p) => p.id == player.id).firstOrNull;
    final index = _picked.indexWhere((p) => p.id == player.id);
    if (changed != null && index != -1) _picked[index] = changed;
    _notify();
  }

  Future<void> removePlayer(Player player) async {
    await _catalog.remove(player);
    _picked.removeWhere((p) => p.id == player.id);
    _players = await _active();
    _notify();
  }
}

const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'á': 'a',
  'ã': 'a',
  'å': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'í': 'i',
  'ì': 'i',
  'ñ': 'n',
  'ô': 'o',
  'ö': 'o',
  'ó': 'o',
  'ò': 'o',
  'õ': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ú': 'u',
  'ÿ': 'y',
  'œ': 'oe',
  'æ': 'ae',
};

/// [text] lowercased, without the common accents.
String _fold(String text) => [
  for (final rune in text.toLowerCase().runes)
    _accents[String.fromCharCode(rune)] ?? String.fromCharCode(rune),
].join();
