# 04: Textes : règles, historique, stats, partage

**Status:** done
**Blocked by:** 01

- `lib/ui/game_rules.dart` (règles complètes avec exemples, traduites fidèlement), `lib/history`, `lib/stats`, `lib/share`.
- Dates et nombres selon la langue (`intl`).
- Tests adaptés ; règles de chaque jeu ouvertes en anglais.

## Comments

- Done. 213 keys in `app_fr.arb` (template, each with an `@key` description) and `app_en.arb`: `rules…` (one key per statement, per game: X01, Cricket, Shanghai, Killer, Halve-It, Golf, Around the Clock, Bob’s 27, Count Up, Baseball, Hit and Beat, Powers of Two, Beer Tap, Combat, Radar, Minigolf, Football, Warlord, Ludo), `history…`, `stats…`, `share…`.
- `gameRules`, `statLines`, `sessionDate`, `averageLabel` and `mprLabel` take an `AppLocalizations`. `gamesCount` is gone (`historyGamesCount` plural). `StatsPeriod.label` is now `label(l10n)`. The date pattern is a key (`historyDatePattern`): "sam. 03/10/2026 · 21:05" in French, "Sat, Oct 3, 2026 · 9:05 PM" in English. Averages and MPR go through `NumberFormat` with the locale: French now has a comma ("80,0", "3,00"), English a dot; percentages are "60 %" in French, "60%" in English.
- English choices: leg/round/inning/visit as fixed by ticket 03; "écurie" is "stable", "pion" is "piece", "fl." is "darts".
- Tests: `test/l10n/english_rules_history_test.dart` (rules of every game and variant in English with no French word or accent, the rules dialog of every GameKind, history list and detail, delete dialogs, stats X01 and Cricket, share, join and keep dialogs, dates fr vs en, decimal comma vs dot). Existing French tests only changed for the decimal comma and the new signatures.
