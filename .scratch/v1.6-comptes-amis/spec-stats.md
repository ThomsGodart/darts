# Spec `stats` : revue des statistiques

**Status:** waiting-for-approval

## Objectif

Des stats justes pour chaque jeu, et les parties jouées chez un ami comptées dans les siennes.

## Décisions

- Revue jeu par jeu (chaque `GameKind`) : ce qui est compté, ce qui manque, ce qui est faux. Rapport écrit dans ce dossier (`stats-review.md`) avant tout changement ; les corrections sont des tickets.
- Un joueur avec compte : ses stats comptent toutes les sessions où son joueur propre apparaît, enregistrées sur ses appareils ou chez un ami, sauf celles qu'il a masquées.
- Une équipe compte pour chacun de ses membres comme aujourd'hui (à confirmer par la revue).

## Critères d'acceptation

- [ ] `stats-review.md` couvre chaque jeu : stats montrées, définition, vérification par un test.
- [ ] Test : Bob joue chez Ana ; ses stats sur son appareil comptent cette session.
- [ ] Test : une session masquée ne compte plus.
