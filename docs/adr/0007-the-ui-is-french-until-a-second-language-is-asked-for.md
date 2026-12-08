# The UI is French until a second language is asked for

**Superseded** by [ADR 0011](0011-the-ui-speaks-french-or-english-through-gen-l10n.md) (2026-12-08). Kept for the record.

Every user-visible string of the app is written in French in the widgets (`Text('Nouvelle session')`), and the tests find widgets by those strings. There is no string table, no `flutter_localizations` message catalog and no ARB files.

## Decision

- The app ships in French only. `MaterialApp` is set to the `fr` locale with the Material delegates, so what the framework itself says (back tooltip, text selection menu, date and number formats, screen-reader labels) is French too, and English is listed as supported so the framework does not fall back oddly.
- The store listings (`docs/release/play-listing-en.md`, `app-store-listing.md`) and the public privacy page (`web/privacy.html`) exist in French and English. They say that the interface is French.
- A full French/English UI is a separate piece of work: extract the strings of every screen to ARB files with `flutter gen-l10n`, then make the tests find widgets by key or by the generated getters. It was not done in the release review because it touches every screen and every test; the risk of the change is higher than the gain while the audience is French-speaking.

## Consequences

- A hard-coded French string is the convention, not a defect, until this ADR is replaced.
- Reviewers should refuse a new English string in the UI.
- The Play and App Store listing in English promises nothing the UI cannot do: it states that the interface is in French.
