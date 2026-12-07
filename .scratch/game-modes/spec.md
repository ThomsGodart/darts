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

## Lot 3 (fait)

Règles proposées le 2026-12-07 et acceptées, précisées en codant. Aucun plateau dessiné : chaque tableau dit en texte ce qu'il faut viser.

### Minigolf (`minigolf`)
- 3, 6 ou 9 trous, positions fixes (`minigolfHoles`, en dixièmes de mètre depuis le départ).
- Chaque fléchette est un coup. Le numéro donne la direction (20 haut, 6 droite, 3 bas, 11 gauche) ; l'anneau la longueur : triple 1 m, simple 2 m, double 3 m. Directions en entiers (pas de trigonométrie) : même résultat partout.
- Balle à 50 cm du trou ou moins : rentrée. Centre (25 ou 50) = putt : rentre à 2 m ou moins, sinon rien. Raté : un coup.
- Chacun joue le trou à son tour, une volée à la fois ; une volée arrêtée tôt compte 3 coups, sauf balle rentrée. Après 3 volées, une balle pas rentrée compte 10.
- Le moins de coups gagne ; à égalité, le premier dans l'ordre de jeu. Stats : coups (score de fin, plus petit = mieux), trous rentrés.

### Football (`football`)
- 2 camps exactement (`GameConfig.maxSides`). Ballon au centre, buts à 6 cases.
- Le premier camp attaque le haut (20), le second le bas (3). Moitié haute (14, 9, 12, 5, 20, 1, 18, 4, 13) : le ballon monte ; moitié basse (10, 15, 2, 17, 3, 19, 7, 16, 8) : il descend ; 6 et 11 : rien. Simple 1, double 2, triple 3 cases. Centre : vers le but attaqué, 1 (25) ou 2 (50).
- Un but compte pour le camp qui attaque ce but, même poussé par l'autre (contre son camp) ; ballon au centre.
- Après 5, 10 ou 15 manches : le plus de buts ; à égalité, but en or. Stats : buts (score de fin), buts contre son camp.

### Warlord (`warlord`)
- 2 joueurs ou plus ; chacun choisit un numéro de départ (comme au Killer).
- Voisins : les deux numéros adjacents sur la cible.
- Toute fléchette sur un numéro libre voisin : pris. Double sur un des siens : fortifié. Triple sur un numéro adverse voisin : fort cassé, sinon pris. Le reste : rien.
- Sans territoire : éliminé. Victoire immédiate à 11 territoires ou en restant seul ; sinon après 10, 15 ou 20 manches, le plus de territoires, puis de forts, puis le premier dans l'ordre.
- Écart avec la proposition : « le plus grand empire tenu une manche complète » est remplacé par la majorité de 11 et la limite de manches, plus simples à suivre à l'écran.
- Stats : territoires, forts, conquêtes.

### Petits chevaux (`horses`)
- 2 à 4 joueurs, 2 ou 4 pions. Piste de 20 cases autour de la cible, départs répartis.
- Deux dés par volée, tirés de la graine de la partie (`HorsesConfig.seed`, comme Radar, ADR 0009).
- Une fléchette sur un numéro égal à un dé (tout anneau) joue ce dé, une fois. Un 6 sort un pion s'il en reste à l'écurie ; sinon le pion le plus avancé avance. Pas de choix du pion : la saisie reste une fléchette.
- Dépasser la dernière case : rentré. S'arrêter sur un pion adverse le renvoie à l'écurie.
- Le premier à rentrer tous ses pions gagne. Stats : rentrés, captures.
