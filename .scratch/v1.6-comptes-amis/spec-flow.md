# Spec `flow` : le parcours de l'app

**Status:** ready-for-agent

## Objectif

Aller de l'ouverture à la première volée en peu de gestes (Q9).

## Décisions

- Barre du bas : Jouer, Historique, Stats. Avatar en haut à droite (module `account`).
- **Jouer** : « Bonjour {nom} » ; la session en cours à reprendre s'il y en a une ; sinon un grand bouton « Nouvelle session ».
- **Nouvelle session** : 1) les joueurs (soi coché, amis et récents d'abord) ; 2) le jeu : grille des jeux affichés + « Aléatoire » ; 3) les règles, préremplies avec les derniers choix ; Commencer.
- **Après une partie** : Revanche, Autre jeu (mêmes joueurs : étape 2), Terminer la session.
- Retour arrière prévisible : du jeu on revient aux joueurs ; une partie en cours demande confirmation avant de quitter.

## Critères d'acceptation

- [x] Depuis l'ouverture, une partie de 501 à deux joueurs récents commence en 4 touchers au plus (comptés depuis Jouer : Nouvelle session, Suivant, X01, Commencer, avec les joueurs de la dernière session préremplis ; test `new_session_flow_test.dart`).
- [x] La grille ne montre que les jeux cochés dans les réglages.
- [x] « Autre jeu » garde les joueurs et l'ordre.
- [x] Bouton retour Android : jamais de sortie de l'app depuis une étape de la nouvelle session.
