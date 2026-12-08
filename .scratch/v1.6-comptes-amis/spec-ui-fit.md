# Spec `ui-fit` : rien ne sort de l'écran

**Status:** waiting-for-approval

## Objectif

Chaque écran tient sur un téléphone, en portrait et en paysage, texte agrandi compris.

## Décisions

- Pas de Tailwind : l'app est en Flutter.
- Tests d'écran sur chaque écran principal et chaque tableau de jeu, aux tailles 320 × 568, 360 × 640, 390 × 844, 412 × 915 et en paysage, avec texte à 100 % et 200 %, en français et en anglais : aucune erreur de débordement (`RenderFlex overflowed`).
- Captures du build web par Playwright aux mêmes tailles, relues à la main.
- Zones de toucher d'au moins 48 × 48.

## Critères d'acceptation

- [ ] Le test de débordement passe pour chaque écran × taille × échelle × langue.
- [ ] Captures relues ; défauts corrigés ou listés en tickets.
