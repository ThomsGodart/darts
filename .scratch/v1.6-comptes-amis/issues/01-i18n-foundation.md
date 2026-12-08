# 01: Fondation i18n

**Status:** ready-for-agent
**Blocked by:** —

- `intl` en dépendance directe ; `l10n.yaml` ; `lib/l10n/app_fr.arb` (modèle), `app_en.arb` ; fichiers générés commités (ADR 0011).
- `MaterialApp` : `supportedLocales` fr, en ; repli en anglais pour les autres langues ; réglage `locale` (Système / Français / English) dans `AppSettings`, appliqué tout de suite.
- Accès `context.l10n`.
- Tests : mêmes clés dans les deux ARB ; résolution de langue (fr, en, de → en) ; réglage gardé au redémarrage.
