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

Les règles de chaque mode sont expliquées en entier dans l'écran « Règles » (`lib/ui/game_rules.dart`), avec un exemple.

## Lot 2 (fait)

### Radar (`radar`)
- 5, 10 ou 15 manches. À chaque manche, trois cibles, les mêmes pour tous : un simple, un double, un triple, sur trois numéros différents (1 à 20, pas de centre).
- Une fléchette dans une cible : 1, 2 ou 3 dégâts. Ailleurs : rien. Une cible peut être touchée plusieurs fois.
- Après la dernière manche : le plus de dégâts ; à égalité, le premier dans l'ordre de jeu.
- Le tirage : une graine tirée au lancement, stockée dans la configuration de la partie (`RadarConfig.seed`) ; les cibles de chaque manche en découlent (générateur de Lehmer, identique sur tous les appareils). Une revanche tire une nouvelle graine.
- Saisie : fléchettes seulement. Pas d'adversaire virtuel.
- Stats : dégâts (score de fin pour les stats globales), cibles touchées.

### Aléatoire
- Pas un mode à part : un bouton de la configuration qui choisit un jeu jouable par les joueurs choisis, et des règles au hasard parmi celles proposées. Le jeu et les règles s'affichent ; on lance ou on change.
- Un X01 tiré est un seul leg. Avec un adversaire virtuel, seuls les jeux saisis au total sont tirés.

## Lot 3 : règles proposées, à confirmer

- **Minigolf** : parcours de 3, 6 ou 9 trous, trou à un point fixe ; le secteur donne la direction, l'anneau la distance ; le moins de coups gagne.
- **Football** : terrain sur la cible, ballon au centre ; le secteur pousse le ballon dans sa direction ; atteindre le but adverse marque ; le plus de buts après 5, 10 ou 15 manches.
- **Warlord** : chaque secteur est un territoire voisin des secteurs adjacents ; simple = prendre un territoire libre voisin, double = fortifier, triple = conquérir un voisin adverse ; le plus grand empire tenu un tour complet gagne.
- **Petits chevaux** : deux dés affichés par manche ; toucher un numéro égal à un dé le joue ; un 6 sort un pion, tomber sur un adversaire le renvoie ; le premier à rentrer ses 4 pions gagne.
