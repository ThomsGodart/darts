# Nouveaux modes de jeu

Demande du 2026-12-07 : dix modes, avec statistiques. Aucune règle publiée n'existe pour la plupart (recherche web sans résultat) : les règles ci-dessous sont les nôtres, écrites à partir de la description demandée. Descriptions et noms de l'app d'origine non repris.

## Décisions

- Livraison par lots, du plus simple au plus long (lot 1 : Hit and Beat, Puissances de deux, Tireuse à bière, Combat ; lot 2 : Radar, Aléatoire ; lot 3 : Warlord, Football, Minigolf, Petits chevaux).
- Le Golf existant reste ; le golf « par direction » s'appellera **Minigolf**.

## Lot 1 (fait)

### Hit and Beat (`hitAndBeat`)
- 2 joueurs ou plus, 3 ou 5 vies.
- Le premier tour fixe la cible (son total). Chaque tour suivant doit l'atteindre (égalité comprise) et devient la nouvelle cible.
- Un tour en dessous coûte une vie ; le joueur suivant fixe alors une nouvelle cible.
- Sans vie : éliminé. Le dernier avec des vies gagne.
- Saisie : total ou fléchettes. Adversaire virtuel : oui.
- Stats de partie : vies, meilleur tour, cibles ratées.

### Puissances de deux (`powersOfTwo`)
- Départ 63, 127, 255 ou 511 ; descendre exactement à 0.
- Le total d'un tour n'est retiré que s'il vaut 1, 2, 4… 128 et ne dépasse pas ce qui reste.
- Le premier à 0 gagne.
- Saisie : total ou fléchettes. Adversaire virtuel : oui (vise la plus grande puissance qui tient).
- Stats : reste, tours comptés.

### Tireuse à bière (`beerTap`)
- 5, 10 ou 15 manches. Chaque fléchette verse son score en ml dans un verre de 500 ml.
- À 500 ml ou plus : une bière ; l'excédent est renversé, le verre suivant part de 0.
- Après la dernière manche : le plus de bières, puis le verre le plus plein.
- Saisie : fléchettes seulement (l'ordre des fléchettes compte). Pas d'adversaire virtuel.
- Stats : bières (score de fin pour les stats globales), verre, ml renversés.

### Combat (`combat`)
- 2 joueurs ou plus, 5 ou 10 vies. Chacun choisit un numéro (comme au Killer).
- Numéro adverse : −1/−2/−3 vies (simple/double/triple). Son propre numéro : +1/+2/+3, sans dépasser le départ.
- Sans vie : éliminé, son numéro ne compte plus. Le dernier debout gagne, sur la fléchette.
- Stats : numéro, vies, dégâts infligés, vies regagnées.

## Lots suivants : règles à arrêter avant de coder

- **Radar** : trois cibles tirées au hasard par tour (une simple, une double, une triple ?), dégâts 1/2/3 ; le hasard doit être enregistré dans le journal pour que la partie se rejoue à l'identique.
- **Aléatoire** : choisit un mode et ses réglages, en un seul leg ; le tirage est enregistré dans la configuration de la partie démarrée, pas rejoué.
- **Warlord, Football, Minigolf, Petits chevaux** : plateau dessiné sur la cible (voisinage des secteurs, direction du tir). Règles détaillées à écrire.
