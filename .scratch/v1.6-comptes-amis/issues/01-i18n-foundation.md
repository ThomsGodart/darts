# 01: Fondation i18n

**Status:** done
**Blocked by:** —

- `intl` en dépendance directe ; `l10n.yaml` ; `lib/l10n/app_fr.arb` (modèle), `app_en.arb` ; fichiers générés commités (ADR 0011).
- `MaterialApp` : `supportedLocales` fr, en ; repli en anglais pour les autres langues ; réglage `locale` (Système / Français / English) dans `AppSettings`, appliqué tout de suite.
- Accès `context.l10n`.
- Tests : mêmes clés dans les deux ARB ; résolution de langue (fr, en, de → en) ; réglage gardé au redémarrage.

## Comments

- Done. `intl: any` added (resolves to 0.20.3 as before). `pumpApp` pins French by writing `locale = fr` in the settings store unless the store already holds a choice; it takes a `locale` argument. Moved to ARB: the language setting labels and the app title. The guard test on literal `Text(...)` is for a later ticket.
