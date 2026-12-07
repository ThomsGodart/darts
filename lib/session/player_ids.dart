import 'events.dart';
import 'player.dart';

/// [event] with every player whose id is a key of [ids] given the id it
/// maps to. A team takes the new ids of its members; a virtual opponent,
/// and anyone not in [ids], keeps theirs. Only a game start names players.
SessionEvent withPlayerIds(SessionEvent event, Map<String, String> ids) =>
    switch (event) {
      GameStarted(:final players, :final config, :final confirmsVisits) =>
        GameStarted(
          players: [for (final p in players) _withId(p, ids)],
          config: config,
          confirmsVisits: confirmsVisits,
        ),
      _ => event,
    };

Player _withId(Player player, Map<String, String> ids) => player.isTeam
    ? Player.team([for (final m in player.members) _withId(m, ids)])
    : Player(
        id: ids[player.id] ?? player.id,
        name: player.name,
        botAverage: player.botAverage,
      );
