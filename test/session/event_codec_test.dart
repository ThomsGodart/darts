import 'package:darts_points_counter/session/event_codec.dart';
import 'package:darts_points_counter/session/events.dart';
import 'package:darts_points_counter/session/session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SessionEvent roundTrip(SessionEvent event) {
    final encoded = encodeEvent(event);
    return decodeEvent(encoded.type, encoded.payload);
  }

  test('an ended visit is stored as such', () {
    expect(roundTrip(const VisitEnded()), isA<VisitEnded>());
  });

  test('a cricket game keeps how it is entered', () {
    for (final input in CricketInput.values) {
      final event = GameStarted(
        players: const [Player(id: 'a', name: 'A')],
        config: CricketConfig(input: input),
      );
      expect((roundTrip(event) as GameStarted).config, event.config);
    }
  });

  test('cricket games recorded before the choice used the keypad', () {
    final encoded = encodeEvent(
      const GameStarted(
        players: [Player(id: 'a', name: 'A')],
        config: CricketConfig(),
      ),
    );
    final decoded = decodeEvent(
      encoded.type,
      Map.of(encoded.payload)..remove('input'),
    );
    expect(
      (decoded as GameStarted).config,
      const CricketConfig(input: CricketInput.keypad),
    );
  });

  test('every game kind is stored under its name and read back', () {
    const configs = [
      X01Config(startScore: 301, outRule: OutRule.straight),
      CricketConfig(variant: CricketVariant.cutThroat),
      ShanghaiConfig(length: ShanghaiLength.oneToTwenty),
      KillerConfig(lives: 5, doublesToKiller: 3),
      HalveItConfig(),
      GolfConfig(holes: 18),
      AroundTheClockConfig(finishOnBull: true),
      Bobs27Config(),
      CountUpConfig(rounds: 10),
      BaseballConfig(),
      HitAndBeatConfig(lives: 5),
      PowersOfTwoConfig(start: 255),
      BeerTapConfig(rounds: 15),
      CombatConfig(lives: 10),
      RadarConfig(rounds: 15, seed: 42),
      MinigolfConfig(holes: 9),
      FootballConfig(rounds: 5),
      WarlordConfig(rounds: 20),
      HorsesConfig(pieces: 4, seed: 7),
    ];
    expect({for (final c in configs) c.kind}, GameKind.values.toSet());
    for (final config in configs) {
      final event = GameStarted(players: const [], config: config);
      expect(encodeEvent(event).payload['kind'], config.kind.name);
      expect((roundTrip(event) as GameStarted).config, config);
    }
  });

  test('a game stored before kinds existed is an X01 game', () {
    final encoded = encodeEvent(
      const GameStarted(players: [], config: X01Config(startScore: 301)),
    );
    final decoded = decodeEvent(
      encoded.type,
      Map.of(encoded.payload)..remove('kind'),
    );
    expect((decoded as GameStarted).config, const X01Config(startScore: 301));
  });

  test('an unknown game kind is refused', () {
    expect(
      () => decodeEvent(EventTypes.gameStarted, {
        'players': const <Object?>[],
        'kind': 'bowling',
      }),
      throwsFormatException,
    );
  });
}
