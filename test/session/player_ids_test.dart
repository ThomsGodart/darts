import 'package:darts_points_counter/session/player_ids.dart';
import 'package:darts_points_counter/session/events.dart';
import 'package:darts_points_counter/session/session.dart' hide SessionEvent;
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ana = Player(id: '1', name: 'Ana');
  const bob = Player(id: '2', name: 'Bob');
  const ids = {'1': 'uuid-ana', '2': 'uuid-bob'};

  test('a game start names its people by their new ids', () {
    final started = withPlayerIds(
      const GameStarted(players: [ana, bob], config: X01Config()),
      ids,
    ) as GameStarted;

    expect([for (final p in started.players) p.id], ['uuid-ana', 'uuid-bob']);
    expect([for (final p in started.players) p.name], ['Ana', 'Bob']);
    expect(started.config, isA<X01Config>());
  });

  test('a team takes its members\' new ids, a bot keeps its own', () {
    final started = withPlayerIds(
      GameStarted(
        players: [
          Player.team(const [ana, bob]),
          Player.bot(60),
        ],
        config: const X01Config(),
      ),
      ids,
    ) as GameStarted;

    final team = started.players.first;
    expect(team.id, 'team:uuid-ana+uuid-bob');
    expect([for (final m in team.members) m.id], ['uuid-ana', 'uuid-bob']);
    expect(started.players.last.id, 'bot:60');
  });

  test('ids not in the map, and other events, are left as they are', () {
    const stranger = Player(id: 'alice', name: 'Alice');
    final started = withPlayerIds(
      const GameStarted(players: [stranger], config: X01Config()),
      ids,
    ) as GameStarted;
    expect(started.players.single.id, 'alice');

    const visit = VisitTotalSubmitted(60, darts: 3);
    expect(withPlayerIds(visit, ids), same(visit));
  });
}
