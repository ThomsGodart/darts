# Navigation stays on Navigator, with a bottom-bar shell

v1.6 adds a bottom bar (Jouer, Historique, Stats), a three-step new session, and a friend link to open (spec-flow.md, DESIGN.md "Navigation").

## Decision

Keep Flutter's `Navigator` (one root navigator, `navigatorKey` in `lib/app.dart:84`). No `go_router`.

- **Shell.** The `home` becomes a `MainShell`: a `Scaffold` with a `NavigationBar` and an `IndexedStack` of the three destinations, so each keeps its scroll and state. The bar is hidden during a game because the game screen is pushed over the shell on the root navigator.
- **New session.** Its three steps are routes pushed in order; "Autre jeu" pushes step 2 with the same players. Leaving a game in progress is guarded with `PopScope` and the existing confirmation.
- **Android back.** From a step: the step before (plain pop). From Historique or Stats: to Jouer (`PopScope` on the shell, `canPop` only on Jouer). From Jouer: leaves the app.
- **Friend link.** `https://thomsgodart.github.io/darts/?ami=XXXXXXXX` (web) and the same URL as an Android App Link / iOS universal link. On start and on each incoming link, the app reads the `ami` parameter and opens the Amis screen with the code filled in; no route table needed. The App Link / universal link files (`assetlinks.json`, `apple-app-site-association` on GitHub Pages) and the platform manifests are part of the friends work; a link opened without the app installed lands on the web app, which handles it the same way.
- **Signed out.** The welcome screen stays the `home`'s other branch (`lib/app.dart:122-134`), and signing out still pops to the first route.

## Considered options

- **`go_router` with a `StatefulShellRoute`.** URL-driven routes, deep links and per-tab navigators in one place. It is a new dependency (owner approval), and it would rewrite every `Navigator.push` and the welcome / sign-out flow for one link and three tabs. Worth reconsidering if the web app needs real URLs per screen.
- **Navigator with a shell (chosen).** No dependency, no rewrite of existing pushes, back behaviour written once.

## Consequences

- The web app keeps one URL; a browser refresh reopens the Jouer tab.
- Per-tab navigation stacks are not kept: anything opened from Historique or Stats is pushed over the shell and hides the bar, as the game does. Accepted (DESIGN.md shows no nested tab navigation).
