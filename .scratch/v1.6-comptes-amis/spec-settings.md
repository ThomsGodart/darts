# Spec `settings` : plus de réglages

**Status:** waiting-for-approval

## Objectif

Régler l'app une fois pour toutes (Q7).

## Réglages

| Réglage | Valeurs | Défaut |
|---|---|---|
| Langue | Système, Français, English | Système |
| Thème | Système, Clair, Sombre | Système |
| Saisie des scores (X01) | Total de la volée, Fléchette par fléchette | Total |
| Saisie au Cricket | Cible, Clavier | Cible |
| Jeux affichés | cases à cocher, au moins un | tous |
| Règles X01 par défaut | 301 / 501 / 701 ; sortie simple / double | 501, double |
| Suggestions de sortie | oui / non | oui |
| Vibration à chaque lancer | oui / non | oui (paquet `vibration` ou `HapticFeedback` intégré, sans dépendance) |
| Écran toujours allumé | oui / non | oui |
| Confirmer avant de finir une partie | oui / non | oui |
| Côté des boutons | Droite, Gauche | Droite |
| Verrouiller en portrait | oui / non | existant |

- Les réglages restent sur l'appareil, pas sur le compte.
- Le choix de saisie fait au cours d'une partie reste possible et ne change pas le réglage.

## Critères d'acceptation

- [ ] Chaque réglage s'applique sans redémarrer et est gardé au redémarrage (test par réglage).
- [ ] Jeux affichés : seuls les jeux cochés apparaissent dans le choix du jeu et « Aléatoire » ne tire que parmi eux ; impossible de tout décocher.
- [ ] Vibration via `HapticFeedback` (pas de nouvelle dépendance).
