# Spec `players` : une liste de joueurs plus courte

**Status:** waiting-for-approval

## Objectif

Choisir les joueurs d'une session sans faire défiler une longue liste (Q8).

## Décisions

- Ordre dans le choix des joueurs : soi, puis amis, puis joueurs des 30 derniers jours (le plus récent d'abord). Les autres sont repliés sous « Autres joueurs (n) ».
- Écran « Joueurs » (Réglages) : sélection multiple, « Retirer ». Un joueur qui n'a jamais joué est supprimé ; un joueur qui a joué est archivé (caché, ses parties restent lisibles). Section « Archivés » avec « Restaurer ».
- Recherche par nom dès 8 joueurs.
- Soi ne peut pas être retiré.

## Critères d'acceptation

- [ ] Avec 40 joueurs dont 3 récents, le choix montre soi + amis + 3 récents, le reste replié.
- [ ] Retirer 5 joueurs d'un coup ; les archivés n'apparaissent plus dans le choix ; leurs parties restent dans l'historique et les stats.
- [ ] Restaurer un archivé le remet dans la liste, avec ses stats.
- [ ] Archiver et restaurer arrivent sur les autres appareils du compte.
