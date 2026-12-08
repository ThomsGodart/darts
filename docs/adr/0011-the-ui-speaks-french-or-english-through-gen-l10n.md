# The UI speaks French or English through gen-l10n

Replaces ADR 0007 (2026-12-08). The app follows the phone's language when it is French or English, and English otherwise; a setting forces one (spec `.scratch/v1.6-comptes-amis/spec-i18n.md`).

## Decision

- **Tool: `flutter gen-l10n`**, Flutter's own generator. ARB files in `lib/l10n/`: `app_fr.arb` is the template (French is the language the strings are written in today), `app_en.arb` the translation. `l10n.yaml` at the root: `arb-dir: lib/l10n`, `template-arb-file: app_fr.arb`, `output-localization-file: app_localizations.dart`, `nullable-getter: false`. Since Flutter 3.32 the generator writes into the source tree (no synthetic `flutter_gen` package); the generated files are committed, like `app_database.g.dart`, so CI needs no extra step.
- **Dependencies.** `flutter_localizations` is already in `pubspec.yaml`. The generated code imports `package:intl`, which must become a direct dependency (`intl: any`, pinned by the Flutter SDK), plus `flutter: generate: true`. **Adding `intl` needs the owner's approval** (map.md: "Demander avant : nouvelle dépendance"). It is already in `pubspec.lock` as a transitive dependency of `flutter_localizations`: no new code is downloaded.
- **Access.** `extension L10n on BuildContext { AppLocalizations get l10n => AppLocalizations.of(this); }` in `lib/l10n/l10n.dart`; widgets write `context.l10n.newSession`.
- **Keys.** lowerCamelCase, prefixed by screen or domain (`homeNewSession`, `friendsCodeUnknown`, `gameNameAroundTheClock`). Plurals and placeholders in ICU form (`{count, plural, one{…} other{…}}`). Every key carries an `@key` description in the template.
- **Locale.** `MaterialApp.locale` is the setting (`locale`: `system`, `fr`, `en`; system gives `null`). `supportedLocales: [fr, en]`; `localeResolutionCallback` returns `fr` for any French device locale and `en` for everything else. The delegates are `AppLocalizations.localizationsDelegates` (Material, Widgets, Cupertino included). Dates and numbers go through `intl`'s `DateFormat` / `NumberFormat` with `Localizations.localeOf(context)`.
- **What is not translated.** Data. A game kind's stored tag (ADR 0002), event types, setting keys, and names written into journals (`Bot 60` from `Player.bot`, team names joined with ` & `) stay as stored: they are in journals already synced and shared. Only their display goes through `lib/ui/game_labels.dart`, which maps a `GameKind` to its label. Proper game names stay the same in both languages (Cricket, Shanghai, Killer, Halve-It, Bob's 27, Count-Up, Baseball, Golf, Minigolf, Football, Warlord, Radar, Combat, Hit and Beat); the others get an English label (Tour de l'horloge → Around the Clock, Puissances de deux → Powers of Two, Tireuse à bière → Beer tap, Petits chevaux → Ludo, to confirm).
- **Domain code stays free of Flutter.** `lib/session/` returns codes and enums (e.g. why a game cannot be played), never a sentence; the UI turns them into text. `AccountUser.suggestedName`'s fallback `'Moi'` moves to the UI too.
- **Tests.** Screen tests find widgets by `Key` (as some already do: `Key('stats-players')`) or by the generated getter (`l10n.homeNewSession`), not by a French literal. `pumpApp` takes a `locale` (default `fr`), so each overflow test runs in both. Two guard tests: both ARB files have the same keys and placeholders; no `Text('…')` with a literal letter outside `lib/l10n/` (a test reading the sources, no new lint package).

## Considered options

- **Keep French only (ADR 0007).** The owner asked for English (Q10).
- **`easy_localization` or `slang`.** Runtime JSON or a code generator of their own: one more dependency and one more way to do what the SDK does.
- **gen-l10n (chosen).** In the SDK, typed getters, ICU plurals, and the Material labels follow the same locale.

## Consequences

- Every screen and every screen test changes once. Done screen by screen, the suite green at each commit; until a screen is done its French literals stay (the guard test lists the files still to do and is made strict at the end).
- The store listings and `web/privacy.html` stop saying the interface is French.
- Reviewers refuse any new user-visible literal, in either language.
- A third language is one more ARB file and one line in `supportedLocales`.
