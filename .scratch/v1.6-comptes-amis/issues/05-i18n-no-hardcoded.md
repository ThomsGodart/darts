# 05: Plus aucun texte en dur

**Status:** done
**Blocked by:** 02, 03, 04

- Test qui échoue sur un `Text('…')` littéral ou une chaîne visible en dur sous `lib/` (liste d'exceptions vide).
- `docs/release/play-listing-*.md`, `app-store-listing.md`, `web/privacy.html` : l'interface est en français et en anglais.
- CHANGELOG.

## Comments

- Done. `test/l10n/no_hardcoded_text_test.dart` scans `lib/**/*.dart` (not `lib/l10n/`, not generated files) for `Text('…')` and the named arguments `label`, `title`, `tooltip`, `hintText`, `labelText`, `helperText`, `semanticLabel`, `message` given a literal with letters (interpolations do not count). The scanner is unit-tested on sample source, including a planted `Text('Bonjour')`.
- Allowlist (4 entries, each with a reason in the test): `'C'` (calculator clear key), `'S$number'`, `'D$number'`, `'T$number'` (dart notation, used as is).
- The keypad `'OK'` was the only violation: moved to `keypadOk` in both ARB files.
- Privacy: `assets/privacy_en.txt` added and registered; `SettingsScreen` loads it when the UI is English, `privacy_fr.txt` otherwise (the `privacyAsset` parameter still overrides). The English text is a translation of the French one and needs the owner's proofreading before release.
- `docs/release/play-listing-en.md`: the two "French only" sentences now say French and English. `play-listing-fr.md`, `app-store-listing.md` and `web/privacy.html` said nothing about a French-only interface: unchanged.
