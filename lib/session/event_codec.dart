import 'dart.dart';
import 'events.dart';
import 'player.dart';
import 'game_config.dart';

/// Stable type tags stored with each event. Renaming one breaks every
/// stored journal unless a database migration rewrites it too (as the
/// schema v3 migration did for `soiree_ended` → `session_ended`).
abstract final class EventTypes {
  static const gameStarted = 'game_started';
  static const visitTotalSubmitted = 'visit_total_submitted';
  static const dartThrown = 'dart_thrown';
  static const visitEnded = 'visit_ended';
  static const numberAssigned = 'number_assigned';
  static const sessionEnded = 'session_ended';
}

Map<String, Object?> _encodeConfig(GameConfig config) => {
  'kind': config.kind.name,
  ...switch (config) {
    X01Config(
      :final startScore,
      :final outRule,
      :final doubleIn,
      :final trackDoubles,
      :final legsToWin,
      :final setsToWin,
    ) =>
      {
        'startScore': startScore,
        'outRule': outRule.name,
        'doubleIn': doubleIn,
        'trackDoubles': trackDoubles,
        'legsToWin': legsToWin,
        'setsToWin': setsToWin,
      },
    CricketConfig(:final variant, :final input) => {
      'variant': variant.name,
      'input': input.name,
    },
    ShanghaiConfig(:final length, :final instantShanghai) => {
      'length': length.name,
      'instantShanghai': instantShanghai,
    },
    KillerConfig(:final lives, :final doublesToKiller) => {
      'lives': lives,
      'doublesToKiller': doublesToKiller,
    },
    HalveItConfig() => const {},
    GolfConfig(:final holes) => {'holes': holes},
    AroundTheClockConfig(:final finishOnBull) => {'finishOnBull': finishOnBull},
    Bobs27Config() => const {},
    CountUpConfig(:final rounds) => {'rounds': rounds},
    BaseballConfig() => const {},
    HitAndBeatConfig(:final lives) => {'lives': lives},
    PowersOfTwoConfig(:final start) => {'start': start},
    BeerTapConfig(:final rounds) => {'rounds': rounds},
    CombatConfig(:final lives) => {'lives': lives},
    RadarConfig(:final rounds, :final seed) => {'rounds': rounds, 'seed': seed},
    MinigolfConfig(:final holes) => {'holes': holes},
    FootballConfig(:final rounds) => {'rounds': rounds},
    WarlordConfig(:final rounds) => {'rounds': rounds},
    HorsesConfig(:final pieces, :final seed) => {
      'pieces': pieces,
      'seed': seed,
    },
  },
};

/// Journals written before game kinds existed hold X01 games only.
GameConfig _decodeConfig(Map<String, Object?> payload) => switch (_decodeKind(
  payload['kind'],
)) {
  GameKind.x01 => X01Config(
    startScore: payload['startScore']! as int,
    outRule: OutRule.values.byName(payload['outRule']! as String),
    doubleIn: payload['doubleIn'] as bool? ?? false,
    trackDoubles: payload['trackDoubles'] as bool? ?? false,
    // Games recorded before matches existed were single legs.
    legsToWin: payload['legsToWin'] as int? ?? 1,
    setsToWin: payload['setsToWin'] as int? ?? 1,
  ),
  GameKind.cricket => CricketConfig(
    variant: CricketVariant.values.byName(payload['variant']! as String),
    // Games recorded before the choice existed used the keypad.
    input: switch (payload['input']) {
      final String name => CricketInput.values.byName(name),
      _ => CricketInput.keypad,
    },
  ),
  GameKind.shanghai => ShanghaiConfig(
    length: ShanghaiLength.values.byName(payload['length']! as String),
    instantShanghai: payload['instantShanghai']! as bool,
  ),
  GameKind.killer => KillerConfig(
    lives: payload['lives']! as int,
    doublesToKiller: payload['doublesToKiller']! as int,
  ),
  GameKind.halveIt => const HalveItConfig(),
  GameKind.golf => GolfConfig(holes: payload['holes']! as int),
  GameKind.aroundTheClock => AroundTheClockConfig(
    finishOnBull: payload['finishOnBull']! as bool,
  ),
  GameKind.bobs27 => const Bobs27Config(),
  GameKind.countUp => CountUpConfig(rounds: payload['rounds']! as int),
  GameKind.baseball => const BaseballConfig(),
  GameKind.hitAndBeat => HitAndBeatConfig(lives: payload['lives']! as int),
  GameKind.powersOfTwo => PowersOfTwoConfig(start: payload['start']! as int),
  GameKind.beerTap => BeerTapConfig(rounds: payload['rounds']! as int),
  GameKind.combat => CombatConfig(lives: payload['lives']! as int),
  GameKind.minigolf => MinigolfConfig(holes: payload['holes']! as int),
  GameKind.football => FootballConfig(rounds: payload['rounds']! as int),
  GameKind.warlord => WarlordConfig(rounds: payload['rounds']! as int),
  GameKind.horses => HorsesConfig(
    pieces: payload['pieces']! as int,
    seed: payload['seed'] as int?,
  ),
  GameKind.radar => RadarConfig(
    rounds: payload['rounds']! as int,
    seed: payload['seed'] as int?,
  ),
};

GameKind _decodeKind(Object? stored) => switch (stored) {
  null => GameKind.x01,
  final String name =>
    GameKind.values.asNameMap()[name] ??
        (throw FormatException('Unknown game kind "$name"')),
  _ => throw FormatException('Unknown game kind "$stored"'),
};

Map<String, Object?> _encodePlayer(Player player) => {
  'id': player.id,
  'name': player.name,
  if (player.isTeam)
    'members': [for (final m in player.members) _encodePlayer(m)],
  'botAverage': ?player.botAverage,
};

/// Players stored before teams and virtual opponents hold neither key.
Player _decodePlayer(Map<Object?, Object?> stored) => Player(
  id: stored['id']! as String,
  name: stored['name']! as String,
  members: [
    for (final m in stored['members'] as List? ?? const [])
      _decodePlayer(m as Map),
  ],
  botAverage: stored['botAverage'] as int?,
);

/// A storable form of an event: a type tag and a JSON-compatible payload.
typedef EncodedEvent = ({String type, Map<String, Object?> payload});

EncodedEvent encodeEvent(SessionEvent event) => switch (event) {
  GameStarted(:final players, :final config, :final confirmsVisits) => (
    type: EventTypes.gameStarted,
    payload: {
      'players': [for (final p in players) _encodePlayer(p)],
      if (confirmsVisits) 'confirmsVisits': true,
      ..._encodeConfig(config),
    },
  ),
  VisitTotalSubmitted(
    :final score,
    :final darts,
    :final dartsAtDouble,
    :final isBust,
  ) =>
    (
      type: EventTypes.visitTotalSubmitted,
      payload: {
        'score': score,
        'darts': darts,
        'dartsAtDouble': ?dartsAtDouble,
        if (isBust) 'bust': true,
      },
    ),
  DartThrown(:final dart) => (
    type: EventTypes.dartThrown,
    payload: {'sector': dart.sector, 'multiplier': dart.multiplier},
  ),
  VisitEnded() => (type: EventTypes.visitEnded, payload: const {}),
  NumberAssigned(:final sector) => (
    type: EventTypes.numberAssigned,
    payload: {'sector': sector},
  ),
  SessionEnded() => (type: EventTypes.sessionEnded, payload: const {}),
};

SessionEvent decodeEvent(String type, Map<String, Object?> payload) =>
    switch (type) {
      EventTypes.gameStarted => GameStarted(
        players: [
          for (final p in payload['players']! as List) _decodePlayer(p as Map),
        ],
        config: _decodeConfig(payload),
        // Games stored before visits were confirmed do not hold the key.
        confirmsVisits: payload['confirmsVisits'] as bool? ?? false,
      ),
      EventTypes.visitTotalSubmitted => VisitTotalSubmitted(
        payload['score']! as int,
        darts: payload['darts']! as int,
        dartsAtDouble: payload['dartsAtDouble'] as int?,
        isBust: payload['bust'] as bool? ?? false,
      ),
      EventTypes.dartThrown => DartThrown(
        Dart.fromStored(
          sector: payload['sector']! as int,
          multiplier: payload['multiplier']! as int,
        ),
      ),
      EventTypes.visitEnded => const VisitEnded(),
      EventTypes.numberAssigned => NumberAssigned(payload['sector']! as int),
      EventTypes.sessionEnded => const SessionEnded(),
      _ => throw FormatException('Unknown event type "$type"'),
    };
