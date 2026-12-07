# A game's luck is drawn once and stored in its rules

Some games leave things to chance: Radar shows three random spots each round. A session is its journal, folded into state on every load, on every device it syncs to, and on every screen it is shared with. The fold must give the same game each time.

The draw happens once, when the session starts the game (`GameConfig.drawn`), and is stored in the game's rules: `RadarConfig.seed` is written into the `GameStarted` event like any other rule. The fold derives every round's spots from the seed with its own small generator (a Lehmer generator), whose sequence is fixed and exact on every platform, web included; `dart:math`'s `Random` makes no such promise across versions or platforms.

A rematch plays the same rules with a fresh draw (`GameConfig.undrawn`), not the same luck.

## Considered options

- **An event per draw** (a "spots drawn" event each round). Exact, but adds an event type every reader of the journal must know, and a draw that a command must remember to record.
- **A seed in the rules** (chosen). Nothing new in the journal's shape, and the fold stays a pure function of the events.

"Aléatoire" draws nothing at play time: it picks a game and rules in the setup, and the game starts with those rules as if chosen by hand.
