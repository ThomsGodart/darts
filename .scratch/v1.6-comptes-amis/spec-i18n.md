# Spec `i18n` : français et anglais

**Status:** waiting-for-approval

## Objectif

L'app parle la langue du téléphone si c'est le français ou l'anglais, l'anglais sinon. Un réglage force l'une ou l'autre (Q10). Remplace l'ADR 0007.

## Décisions

- `flutter gen-l10n` : `lib/l10n/app_fr.arb` (modèle) et `app_en.arb` ; accès `context.l10n.xxx`.
- Tout est traduit, écrans de règles compris (`lib/ui/game_rules.dart`), libellés de jeux, messages d'erreur, notifications du partage.
- Formats de date et de nombre selon la langue (`intl`).
- Les noms de jeux restent tels quels quand ils sont des noms propres (Cricket, Shanghai, Killer) ; les autres sont traduits.
- Les tests trouvent les widgets par `Key` ou par le texte généré, plus par des chaînes françaises en dur.

## Critères d'acceptation

- [ ] Plus aucune chaîne visible en dur dans `lib/` (vérifié par un test qui parcourt les `Text('...')` littéraux, ou par lint).
- [ ] Téléphone en anglais : toute l'app en anglais ; en allemand : en anglais ; en français : en français.
- [ ] Réglage « Langue » : Système / Français / English, appliqué tout de suite, gardé au redémarrage.
- [ ] Les deux ARB ont les mêmes clés (test).
- [ ] Fiches des stores et `web/privacy.html` ne disent plus « interface en français ».
- [ ] ADR 0011 remplace l'ADR 0007.
