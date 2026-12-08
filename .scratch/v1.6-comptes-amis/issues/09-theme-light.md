# 09: Thème Clair

**Status:** done
**Blocked by:** 05

- Thème clair depuis la même graine, `DartsTokens` réglés pour fond clair ; réglage `themeMode` Sombre (défaut) / Clair / Système.
- Tests : contrastes des deux thèmes (`lib/theme/contrast.dart`) ; réglage gardé.

## Comments

- Done. `lightAppTheme` added in `lib/theme/app_themes.dart`; `DartsApp` passes `theme: lightAppTheme`, `darkTheme: themeById(themeId)`, `themeMode` from `AppSettings.themeMode` (key `themeMode`, default dark, unknown value means dark). Settings "Thème" radio group (keys `theme-dark|light|system`). Contrast tests run on both themes; light ratios in DESIGN.md.
- `appThemes` / `themeId` now only select the dark theme; the catalog is close to pointless but was left in place.
