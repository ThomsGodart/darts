# Revue des stats

Ticket 21. Aucun code changé. Les corrections vont au ticket 22.

Date : 2026-12-08. Branche v1.6.

## Comment lire

- Trois endroits montrent des stats :
  - **Fin de partie** : `gameStats` et `gameOverStats` (`lib/ui/game_stats.dart:13`, `:219`). Valeurs lues sur la partie.
  - **Récap de session** : `sessionStats` (`lib/ui/game_stats.dart:197`). Seulement X01 (moyenne) et Cricket (MPR). Affiché dans l'historique (`lib/history/session_detail_screen.dart:60`).
  - **Écran des stats** : `statsOf` (`lib/session/stats.dart:240`) puis `statLines` (`lib/stats/stat_lines.dart:20`). Un jeu à la fois, par personne.
- Règles communes de `statsOf` (`stats.dart:240-277`) :
  - Les gens sont reconnus par `id` (`stats.dart:250`). Un renommage ne coupe pas la stat.
  - Les adversaires virtuels sont exclus (`stats.dart:249`). Testé : `test/session/bot_and_teams_test.dart:118`.
  - Une équipe compte pour chaque membre : partie jouée et gagnée (`stats.dart:257-260`). Pour X01 et Cricket, un membre ne compte que ses propres volées (`stats.dart:339`, `Player.thrownBy`, `player.dart:55`). Testé : `bot_and_teams_test.dart:210` et `:229`.
  - Parties jouées, victoires, records : parties **terminées** seulement (`stats.dart:257`). Fléchettes, moyenne, MPR : toutes les fléchettes, parties inachevées comprises (X01 : `stats_test.dart:69`, Cricket : `stats_test.dart:139`).
  - Un match (X01 en plusieurs manches) compte quand il est décidé (`stats.dart:261`, `match.dart:42`). Testé : `stats_test.dart:94`.
  - Pour les jeux hors X01 et Cricket, la stat est le score final de la partie terminée (`_finalScore`, `stats.dart:297-325`). Aucune stat par fléchette.
- Les tests que j'ai relancés passent : `stats_test`, `checkout_rate_test`, `mpr_test`, `bot_and_teams_test`, `match_test`, `game_stats_test`, `stats_screen_test` (74 tests).
- Les cas marqués "vérifié" viennent d'un test jetable hors du dépôt (dossier scratchpad). Rien n'est commité.

## Erreurs trouvées (résumé)

| Id | Où | Gravité |
|---|---|---|
| E1 | Cricket : le MPR de l'écran des stats compte les marques sur un numéro mort. Pas le MPR de la fin de partie. | Moyenne |
| E2 | Golf, Minigolf, Count-Up, Beer tap, Radar, Shanghai : moyenne et meilleur score mélangent des formats différents. | Moyenne |
| E3 | Golf, Shanghai, Halve-It, Count-Up, Bob's 27, Baseball : une égalité donne la victoire au premier joueur. | Moyenne |
| E4 | X01 : un tour annulé saisi fléchette par fléchette compte les fléchettes lancées, saisi en total il en compte 3. | Basse |
| E5 | X01 en équipe : un membre qui n'a lancé aucune fléchette a la partie jouée et gagnée. | À décider |

Total : 0 grave, 3 moyennes, 1 basse, 1 à décider.

## X01

**Stats montrées**

- Fin de partie : moyenne 3 fléchettes et max (`game_stats.dart:14-26`).
  - Moyenne = points marqués ÷ fléchettes lancées × 3 (`state.dart:12`, `:174`).
  - Max = plus haut `Visit.points` (`state.dart:132`) : un tour annulé vaut 0.
  - Dans une équipe : valeurs de l'équipe, pas du membre.
- Fin de partie dès la 2e partie : "moy. session" (`game_stats.dart:225`, `state.dart:49`). Toutes les manches X01 de la session, parties inachevées comprises. Les lignes de session comprennent les adversaires virtuels et les équipes (une équipe a son propre id `team:…`).
- Récap de session : même moyenne (`game_stats.dart:207`).
- Écran des stats (`stat_lines.dart:30-73`, `stats.dart:381-412`) :
  - Parties, victoires, taux (`stats.dart:110`).
  - Moyenne : même formule que ci-dessus, sur toutes les parties filtrées.
  - Moyenne des 9 premières : points et fléchettes des 3 premières volées de chaque partie, de la personne (`stats.dart:387-390`).
  - Meilleure volée, 60+, 100+, 140+, 180 : sur `points` (`stats.dart:391-395`). Les seuils sont cumulatifs : un 180 compte aussi dans 60+, 100+ et 140+.
  - Checkout % = sorties réussies ÷ fléchettes lancées sur une sortie possible (`stat_lines.dart:45-51`, `stats.dart:156`). Seules les volées qui disent leur nombre comptent.
  - Meilleure sortie = points de la volée gagnante (`stats.dart:401`). C'est bien le score de départ de la volée, donc la valeur de la sortie.
  - Manche la plus courte, fléchettes par manche gagnée : seulement quand on joue seul (`stats.dart:406`).
  - Fléchettes lancées, matchs joués et gagnés.

**Vérification contre les règles et les conventions**

- Tour annulé = 0 point, avec ses fléchettes : oui (`Visit.points`, `state.dart:132`). Voir E4 pour le nombre de fléchettes.
- Sortie à la 1re ou 2e fléchette : oui. Vérifié : reste 40, un D20 donne 1 fléchette, moyenne 120,0, victoire. Saisie en total : le joueur dit 1, 2 ou 3 fléchettes (`session_facade.dart:186-199`).
- Tour terminé avant 3 fléchettes (hors sortie) : les fléchettes manquantes sont des ratés, tour compté pour 3 (`fold.dart:404-410`). Correct.
- Moyenne des 9 premières : correcte, sauf que pour un membre d'équipe ce sont ses 3 premières volées à lui.
- Checkout % : méthode "fléchettes sur un double". Les fléchettes lancées avec une sortie possible comptent (`state.dart:328`, le plein centre compte). Testé : `checkout_rate_test.dart:21-59`. En saisie par total, rien n'est compté sauf si le joueur le dit (`trackDoubles`). Testé : `checkout_rate_test.dart:62-90`. C'est documenté (`game_config.dart:138-141`).
- Meilleure sortie en équipe : seul le membre qui a lancé la dernière volée l'a (`stats.dart:396`). Testé : `bot_and_teams_test.dart:244`.
- Adversaires virtuels exclus : oui.
- Parties inachevées : fléchettes oui, parties et victoires non. Testé.
- Match : `matchesPlayed` compte une fois par match décidé, pour tous les joueurs de la manche décisive (`stats.dart:261-264`). Gagnant = `matchOf(...).winner`. Les manches comptent aussi comme parties jouées et gagnées, donc le taux de victoire est par manche. Cohérent, mais à savoir.
- Pas de filtre sur la règle de sortie (double, simple, master) ni sur double-in : une moyenne en sortie simple se mélange à une moyenne en sortie double. Basse, pas une erreur de calcul.

**Tests**

- Moyenne, 9 premières, volées par taille, meilleure sortie, manche courte, fléchettes : `test/session/stats_test.dart:14-42`.
- Tour annulé pas un 100+ : `stats_test.dart:44`.
- Cumul sur sessions : `stats_test.dart:51`.
- Parties inachevées : `stats_test.dart:69`.
- Filtre score de départ : `stats_test.dart:79`.
- Match : `stats_test.dart:94`.
- Moyenne partie : `test/session/busts_and_checkouts_test.dart:180-211` (tour annulé saisi en total : 3 fléchettes, `:205`).
- Moyenne de session : `test/session/mpr_test.dart:64`, `session_cycle_test.dart:127`.
- Tableaux de fin de partie : `test/ui/game_stats_test.dart:17`, `:73`, `:86`.
- Équipes : `bot_and_teams_test.dart:176-250`.
- Aucun test : tour annulé saisi fléchette par fléchette (E4). Meilleure volée affichée par `gameStats` pour un tour annulé.

**Erreurs**

- **E4 (basse).** Un tour annulé saisi fléchette par fléchette compte seulement les fléchettes lancées jusqu'à l'annulation (`fold.dart:404-408` : pas de ratés ajoutés quand `isBust`). Saisi en total, il en compte 3 (`events.dart:31`, défaut `dartsPerVisit`). Vérifié : reste 40, un T20 puis "fin de tour" donne `score=60 darts=1 bust=true` ; le même tour en total donne `darts=3`. Cas chiffré : départ 101, volée 1 = 60 (reste 41), volée 2 = T20 qui dépasse. Fléchette par fléchette : 60 ÷ 4 × 3 = 45,0. En total : 60 ÷ 6 × 3 = 30,0. La même partie donne deux moyennes selon le mode de saisie. La convention des compteurs courants est 3 fléchettes pour un tour annulé (à confirmer par le propriétaire). Le test `busts_and_checkouts_test.dart:205` dit déjà "its three darts count" : le code ne le fait pas en saisie par fléchette. Plus petite correction : dans `_x01EndVisit`, compter `dartsPerVisit` fléchettes quand `isBust` (laisser `thrown` tel quel). Ajouter un test fléchette par fléchette.
- **E5 (à décider).** Équipe : un membre qui n'a lancé aucune fléchette a la partie jouée et gagnée. Vérifié : équipe Alice & Bob (+ un adversaire virtuel), reste 40, Alice sort en 1 fléchette. Bob : `played=1 won=1 darts=0 avg=null`. La spec dit "comme aujourd'hui" (`spec-stats.md`, décision 3) et le glossaire aussi (`CONTEXT.md`, Stats). Je confirme le comportement. À noter seulement : la moyenne d'un tel membre est vide alors que son taux de victoire compte la partie.

**Manques**

- Aucun obligatoire. Option : le nombre de 180 sur le tableau de fin de partie. Les 100+ et 180 de la manche ne sont visibles qu'à l'écran des stats.

## Cricket

**Stats montrées**

- Fin de partie : points et MPR (`game_stats.dart:27-35`).
  - MPR = `marksHit` ÷ tours joués (`state.dart:484`). `marksHit` ne compte pas les marques sur un numéro fermé par tous (`fold.dart:454`). Le tour en cours compte (`state.dart:476`). Le tour gagnant compte entier même en moins de 3 fléchettes.
- Fin de partie, 2e partie : "MPR session" (`state.dart:64`), même règle.
- Récap de session : MPR (`game_stats.dart:208`).
- Écran des stats (`stat_lines.dart:74-111`, `stats.dart:414-433`) :
  - MPR = somme de `cricketMarks.marks` de chaque fléchette ÷ tours terminés (`stats.dart:417`, `:470`).
  - Meilleur tour, tours de 5+, 7+, 9 marques (`:420-423`).
  - Tours par partie, partie la plus courte, points par partie : parties terminées, côté de la personne (`:426-432`). En Cut-throat les points sont une pénalité : le libellé ne le dit pas.
  - Bulls = fléchettes dans le centre (`:424`).
  - Tours joués.
- Variantes jamais mélangées à l'écran (`stats_screen.dart:153`).

**Vérification**

- MPR = marques ÷ tours, pas ÷ fléchettes × 3. C'est la convention. Les marques de dépassement qui marquent comptent. Les marques sur un numéro mort ne comptent pas côté partie (`mpr_test.dart:37`).
- Marques sans effet : une marque sur un numéro fermé par tous ne compte pas (côté partie). Une marque en plus sur un numéro que vous avez fermé et qu'un adversaire a ouvert compte, et marque des points.
- Parties inachevées : les tours terminés comptent, parties et victoires non (`stats_test.dart:139`).
- Équipe : tours de chaque membre (`part.own`, `stats.dart:416`). Parties et victoires pour chacun.
- Adversaires virtuels : ne jouent pas au Cricket (`takesTotals` faux). Exclus de toute façon.

**Tests**

- MPR de partie : `mpr_test.dart:9-50`.
- MPR de session : `mpr_test.dart:70-80`, `cricket_test.dart:215`.
- Écran des stats (MPR, tours par marques, bulls) : `stats_test.dart:117`. Partie terminée : `:143`. Variantes : `:174`.
- Affichage de fin de partie : `game_stats_test.dart:26`.
- Aucun test : une marque sur un numéro mort dans les stats de l'écran (E1).

**Erreurs**

- **E1 (moyenne).** Le MPR et les tours à 5/7/9 marques de l'écran des stats comptent les marques sur un numéro mort. Pas le MPR de la fin de partie ni de la session. Vérifié : Alice lance un T20, Bob un T20 (le 20 est alors fermé par tous : mort), puis Alice un 2e T20. Alice a joué 2 tours. MPR session = 1,5 (3 marques ÷ 2) ; MPR partie = 1,5 ; **MPR écran des stats = 3,0** (6 marques ÷ 2). La même donnée donne deux chiffres. Le test `mpr_test.dart:37` fixe la règle : une marque sur un numéro mort n'est pas une marque. Plus petite correction : dans `addCricket`, ne pas compter les marques d'une fléchette sur un numéro déjà fermé par tous avant elle (rejouer les marques du tour sur le tableau, ou garder les marques comptées par tour dans `CricketScore`). Les tours de 5, 7, 9 marques et "meilleur tour" doivent suivre la même règle.

**Manques**

- Aucun obvie. Option : afficher le MPR en Cut-throat avec un libellé "points reçus".

## Shanghai

**Stats montrées**

- Fin de partie : points (`game_stats.dart:37`). Somme des fléchettes dans le numéro de la manche (`fold.dart:497`).
- Écran : parties, victoires, score moyen et meilleur score = points finaux, le plus haut (`stats.dart:300`, `:486`).

**Vérification**

- Un Shanghai instantané arrête la partie : le gagnant n'a pas forcément le plus de points, et son score est celui du moment (`fold.dart:503`). Les moyennes de score sont donc tirées vers le bas. À savoir, pas une erreur.
- Les parties de 7 numéros (1 à 7 ou 14 à 20) et de 20 numéros sont mélangées : voir E2.
- Égalité en fin de partie : premier joueur gagne (`_firstBest`, `fold.dart:530`, `:700`). Voir E3.

**Tests** : score du jeu dans `test/session/shanghai_test.dart`. Stat de score : aucun test.

**Erreurs** : E2, E3.

**Manques** : nombre de Shanghai réalisés (1 stat attendue des joueurs). Donnée facile à tirer du journal.

## Killer

**Stats montrées**

- Fin de partie : numéro, vies (`game_stats.dart:43`). Pas de score final.
- Écran : parties, victoires (`stat_lines.dart:112`, `_finalScore` renvoie null).

**Vérification** : victoire = dernier en vie (`fold.dart:570`). Une partie inachevée ne compte pas. Rien d'autre.

**Tests** : fin de partie `game_stats_test.dart:38`. Ligne sans score : `stats_screen_test.dart:189`. La victoire elle-même : `killer_test.dart`.

**Erreurs** : aucune.

**Manques** : aucun obvie.

## Halve-It

**Stats montrées**

- Fin de partie : points (`game_stats.dart:53`).
- Écran : parties, victoires, score moyen, meilleur score (le plus haut).

**Vérification** : points = somme des fléchettes dans la cible, divisé par 2 arrondi au-dessus sans touche (`fold.dart:644`). Conforme aux règles (`rulesHalveItHalve`). Égalité : premier joueur (E3).

**Tests** : jeu `halve_it_test.dart`. Stat : aucun test.

**Erreurs** : E3.

**Manques** : aucun obvie.

## Golf

**Stats montrées**

- Fin de partie : coups (`game_stats.dart:59`).
- Écran : parties, victoires, score moyen et meilleur score = **le moins de coups** (`lowerScoreWins`, `stats.dart:293`, `:486`).

**Vérification**

- Le meilleur score est bien le plus bas. Testé : `stats_test.dart:214`.
- La dernière fléchette décide des coups de chaque trou (`fold.dart:678`, `golfStrokes`, `game_config.dart:427`). Conforme aux règles.
- Les parties de 9 et de 18 trous sont mélangées : E2.
- Égalité : premier joueur gagne : E3.

**Tests** : `stats_test.dart:214` (meilleur = le moins, moyenne). Jeu : `golf_test.dart`.

**Erreurs**

- **E2 (moyenne).** Le filtre de l'écran ne propose que le score de départ X01 et la variante Cricket (`stats_screen.dart:140-155`). Pas de filtre sur le nombre de trous. Vérifié : une partie de 9 trous seule en 45 coups, une de 18 trous en 90 : moyenne 67,5 coups, meilleur 45. La moyenne ne veut rien dire, et le meilleur score vient toujours des 9 trous. Même problème : Minigolf (3, 6, 9 trous), Count-Up (8 ou 10 manches), Beer tap (5, 10, 15 manches), Radar (5, 10, 15 manches), Shanghai (7, 7 ou 20 numéros). Plus petite correction : généraliser le filtre `startScore` en un filtre "format" tiré de la config (trous, manches, longueur), avec les mêmes puces que le score de départ quand il y a plus d'un format. Test : deux formats, stats séparées.
- **E3 (moyenne).** Vérifié : deux joueurs, 9 trous manqués chacun (45 coups chacun). Alice est "gagnante", Bob a `won=0`. Le premier joueur gagne toutes les égalités. Les règles ne le disent que pour Radar et Minigolf (`rulesRadarEnd`, `rulesMinigolfEnd`). Pour Golf, Shanghai, Halve-It, Count-Up, Bob's 27 : silence, le gagnant est quand même désigné (`fold.dart:530`, `:654`, `:688`, `:875`, `:846`). Baseball joue des manches de plus jusqu'au 20 (`fold.dart:905-908`) : l'égalité n'arrive qu'après la manche 20. Beer tap départage par le verre le plus plein, puis premier joueur. Conséquence : le taux de victoire du premier joueur est gonflé. Deux choix, au propriétaire : (a) ne pas compter de victoire quand le meilleur score est partagé (un test dans `statsOf` : comparer `_finalScore` des autres côtés), (b) garder la règle et la dire dans les règles de chaque jeu. Je recommande (a) : c'est local à `stats.dart`, pas de changement de jeu.

**Manques** : meilleur score par format (voir E2). Rien d'autre.

## Around the Clock

**Stats montrées**

- Fin de partie : cibles touchées (`game_stats.dart:65`).
- Écran : parties, victoires (pas de score final, `_finalScore` null).

**Vérification** : victoire = première personne à toucher la dernière cible (`fold.dart:794`). Parties de 20 ou 21 cibles (centre) mélangées, mais seul le taux de victoire est montré : sans effet.

**Tests** : jeu `more_games_test.dart`. Stat : `stats_screen_test.dart:189` (ligne sans score, pour Killer). Pas de test spécifique à ce jeu.

**Erreurs** : aucune.

**Manques** : le moins de volées pour finir (la donnée est dans la partie : `visitsPlayed` ÷ joueurs). Stat attendue d'un jeu de course.

## Bob's 27

**Stats montrées**

- Fin de partie : points (`game_stats.dart:71`).
- Écran : parties, victoires, score moyen, meilleur score (le plus haut).

**Vérification**

- Score final de chacun, éliminés compris. Un joueur éliminé a un score à 0 ou moins : il baisse la moyenne. Conforme aux règles (`rulesBobsOut`).
- Si tout le monde est éliminé, le dernier éliminé gagne alors que son score n'est pas le plus haut (`fold.dart:832-839`). Le taux de victoire est juste ; le "meilleur score" est juste aussi (un score négatif peut être le meilleur d'une personne).
- Égalité de fin : premier joueur (E3).

**Tests** : jeu `more_games_test.dart`. Stat de score : aucun test.

**Erreurs** : E3.

**Manques** : le dernier numéro atteint (jusqu'où la personne a tenu). Optionnel.

## Count-Up

**Stats montrées**

- Fin de partie : points (`game_stats.dart:77`).
- Écran : parties, victoires, score moyen, meilleur score (le plus haut).

**Vérification** : points = somme des fléchettes. Saisie en total ou par fléchette. Parties de 8 et 10 manches mélangées (E2). Égalité : premier joueur (E3).

**Tests** : score et victoire, `stats_test.dart:191`. Jeu : `more_games_test.dart`, `confirmed_visits_test.dart`.

**Erreurs** : E2, E3.

**Manques** : moyenne par volée (score ÷ manches), qui évite justement le mélange 8 ou 10 manches. Une stat obvie pour ce jeu.

## Baseball

**Stats montrées**

- Fin de partie : runs (`game_stats.dart:83`).
- Écran : parties, victoires, score moyen, meilleur score (le plus haut).

**Vérification** : runs = 1, 2 ou 3 par fléchette dans le numéro de la manche (`fold.dart:893`, `runsOf`). Manches supplémentaires en cas d'égalité : le score final en profite (parties plus longues, moyenne plus haute). Faible.

**Tests** : jeu `more_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune de plus (E3 à la manche 20 seulement).

**Manques** : aucun obvie.

## Hit and Beat

**Stats montrées**

- Fin de partie : vies, meilleure volée, cibles manquées (`game_stats.dart:89`).
- Écran : parties, victoires (pas de score final).

**Vérification** : victoire = dernier avec des vies (`fold.dart:956`). Saisie en total possible. Les adversaires virtuels jouent mais sont exclus.

**Tests** : jeu `batch1_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune.

**Manques** : la meilleure volée n'est qu'en fin de partie (donnée `bestVisit`). Un record "meilleure volée" cumulé serait obvie. À garder pour plus tard.

## Powers of Two

**Stats montrées**

- Fin de partie : reste, volées comptées (`game_stats.dart:103`).
- Écran : parties, victoires.

**Vérification** : victoire = premier à 0 (`fold.dart:985`). Départs 63, 127, 255, 511 mélangés, mais seul le taux de victoire est montré : sans effet.

**Tests** : jeu `batch1_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune.

**Manques** : aucun obvie.

## Beer tap

**Stats montrées**

- Fin de partie : bières, verre, renversé (ml) (`game_stats.dart:110`).
- Écran : parties, victoires, score moyen et meilleur score = bières (`stats.dart:310`).

**Vérification** : victoire = le plus de bières, puis verre le plus plein, puis premier joueur (`fold.dart:1021`). Formats de 5, 10, 15 manches mélangés (E2).

**Tests** : jeu `batch1_games_test.dart`. Stat : aucun test.

**Erreurs** : E2.

**Manques** : aucun obvie.

## Combat

**Stats montrées**

- Fin de partie : numéro, vies, dégâts, soins (`game_stats.dart:120`).
- Écran : parties, victoires.

**Vérification** : victoire = dernier debout (`fold.dart:1086`). Dégâts et soins ne sont pas cumulés à l'écran.

**Tests** : jeu `batch1_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune.

**Manques** : dégâts infligés cumulés et par partie (donnée `damageDealt` déjà tenue). Stat attendue.

## Radar

**Stats montrées**

- Fin de partie : dégâts, cibles touchées (`game_stats.dart:182`).
- Écran : parties, victoires, score moyen et meilleur score = dégâts (`stats.dart:312`).

**Vérification** : les cibles sont tirées d'une graine stockée avec la partie, donc les mêmes pour tous (`game_config.dart:733`). Mais deux parties n'ont pas les mêmes cibles : les dégâts de deux parties ne se comparent que d'un même nombre de manches (E2). Égalité : premier joueur, dit dans les règles (`rulesRadarEnd`).

**Tests** : jeu `batch2_games_test.dart`. Stat : aucun test.

**Erreurs** : E2.

**Manques** : aucun obvie.

## Minigolf

**Stats montrées**

- Fin de partie : coups, trous réussis (`game_stats.dart:140`).
- Écran : parties, victoires, score moyen et meilleur score = **le moins de coups** (`lowerScoreWins`, `stats.dart:293`). Le trou réussi n'y est pas.

**Vérification**

- Meilleur score = le plus bas : oui. **Non testé** pour Minigolf (le test du Golf ne couvre pas ce jeu).
- Coups : une volée arrêtée avant 3 fléchettes compte 3 coups, une balle pas rentrée après 3 volées compte 10 (`fold.dart:1203-1207`). Conforme aux règles.
- 3, 6 ou 9 trous mélangés : E2. Égalité : premier joueur, dit dans les règles.

**Tests** : jeu `batch3_games_test.dart`. Stat : aucun test.

**Erreurs** : E2.

**Manques** : trous réussis cumulés (déjà dans le tableau de fin de partie, absent de l'écran). Un test du "meilleur = le moins" pour ce jeu.

## Football

**Stats montrées**

- Fin de partie : buts, buts contre son camp (`game_stats.dart:147`).
- Écran : parties, victoires, score moyen et meilleur score = buts (le plus haut, `stats.dart:314`).

**Vérification** : pas d'égalité possible (but en or, `fold.dart:1273`, `:1298-1301`). Les manches (5, 10, 15) changent peu le nombre de buts, mais E2 s'applique en principe. Équipes : le côté compte pour chaque membre.

**Tests** : jeu `batch3_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune de plus.

**Manques** : buts contre son camp cumulés (donnée présente). Optionnel.

## Warlord

**Stats montrées**

- Fin de partie : territoires, forts, conquêtes (`game_stats.dart:154`).
- Écran : parties, victoires.

**Vérification** : victoire = plus de la moitié du tableau ou dernier joueur, sinon le plus de territoires puis de forts (`fold.dart:1386`, `:1415`). Rien d'autre.

**Tests** : jeu `batch3_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune.

**Manques** : aucun obvie.

## Petits chevaux (Horses)

**Stats montrées**

- Fin de partie : pions arrivés, captures (`game_stats.dart:172`).
- Écran : parties, victoires.

**Vérification** : victoire = tous les pions arrivés (`fold.dart:1468`). Les dés viennent d'une graine : la chance compte, la stat de victoire aussi. Normal.

**Tests** : jeu `batch3_games_test.dart`. Stat : aucun test.

**Erreurs** : aucune.

**Manques** : aucun obvie.

## Sessions d'un ami

Ce que dit l'ADR 0012 et la spec `spec-stats.md` : les stats d'un joueur avec compte comptent toutes les sessions où son joueur propre apparaît, chez lui ou chez un ami, sauf celles masquées. Une équipe compte pour chaque membre. Ce point est confirmé par la revue : le code le fait déjà, y compris le test `bot_and_teams_test.dart:229`.

**Comment les stats sont clés aujourd'hui**

- Par `person.id` (`stats.dart:250`). L'id d'un ami dans un journal est son joueur propre (ADR 0012, "Who a friend is"). Donc, une fois la session de l'ami dans la liste des parties, ses parties se rangent déjà sous le même id. Pas de changement de calcul pour ça.
- `playedGames` reçoit des `SessionRecord` (`stats.dart:26`) venant de `repository.played()` (`session_launcher.dart:224`). Cette liste ne contient aujourd'hui que les sessions de l'appareil.

**Ce qui doit changer**

1. **La source.** `played()` (ou un équivalent) doit rendre les sessions d'amis, sans celles masquées (`hidden`). Le filtre de masquage se fait à la source, avant `statsOf`. `PlayedGame` ne porte pas d'identifiant de session ni son origine (`stats.dart:9`) : `statsOf` ne peut pas filtrer. Ajouter `sessionId` à `PlayedGame` si on veut dédupliquer (point 4).
2. **L'ordre.** `playedGames` suppose que les enregistrements arrivent du plus récent au plus ancien et les inverse (`stats.dart:27`). Avec des sessions d'amis mêlées, il faut les trier explicitement par date de création. L'ordre fixe "le dernier nom" (`stats.dart:251`) et l'ordre des colonnes.
3. **Le nom.** `statsOf` donne à la personne le nom de sa dernière partie (`stats.dart:251`). Dans une session d'ami, le nom est celui que l'ami a tapé ("Bobby"). Il ne doit pas renommer la personne chez elle. Prendre le nom du catalogue pour un id connu, et le nom du journal seulement sinon.
4. **Les doublons.** L'ADR 0012 accepte qu'une copie gardée d'un partage en direct (ADR 0006) et la session d'ami synchronisée soient deux entrées de l'historique. Pour les stats, ce serait un double comptage : mêmes fléchettes, mêmes victoires, deux fois. Il faut une règle (exclure la copie gardée quand la session d'ami existe, ou comparer les journaux). À trancher au ticket 22 avant de brancher la source.
5. **Qui est affiché.** `_peopleOf` (`stats_screen.dart:70`) et `statsOf` listent tout le monde présent dans les parties. Avec les sessions d'amis, des gens qui ne sont pas dans le catalogue de B (invités d'Ana, amis d'Ana) apparaîtraient. L'ADR dit que ces joueurs ne sont pas ajoutés au catalogue. Limiter l'écran aux joueurs du catalogue (dont le joueur propre et les amis). Les stats d'un ami sur l'appareil de B ne comptent que ce qui a été partagé avec B : c'est normal et sans conséquence tant que l'écran ne les présente pas comme celles de l'ami.
6. **"Lier à un ami".** L'ADR dit que l'historique et les stats montrent les parties de l'ancien joueur P avec celles de l'ami, ids résolus par `linked_to` pour l'affichage. Aujourd'hui rien ne fait ça. Il faut une table d'alias `id -> id` appliquée avant de ranger les tallies (`stats.dart:250`) et avant le filtre des joueurs masqués (`statsHiddenPlayers`).
7. **L'id propre est stable** (ADR 0012, "The own player's id becomes permanent"). Les stats n'ont rien d'autre à gérer. Une fusion locale d'avant la v1.6 qui aurait changé un id reste hors périmètre.
8. **Dates.** `since` (`stats.dart:74`) utilise `gameStartedAt` : pour une session d'ami, ce sont les dates du journal de l'ami. Aucun changement, vérifier seulement que `SessionRecord.gameStartedAt` est rempli pour ces sessions (sinon repli sur `createdAt`).

**Tests à écrire** (spec) : Bob joue chez Ana, ses stats comptent cette session. Une session masquée ne compte plus. Plus : la copie gardée ne compte pas deux fois ; le nom du catalogue l'emporte sur le nom du journal.

## Corrections proposées pour le ticket 22

Par ordre :

1. **E1, MPR du Cricket.** Faire suivre à `addCricket` (`stats.dart:414`) la règle du numéro mort de `marksHit` (`fold.dart:454`). Tester avec le cas Alice/Bob (3,0 doit devenir 1,5).
2. **Sessions d'un ami, points 1, 2, 3, 4.** Source sans les masquées, tri explicite, nom du catalogue, pas de double comptage. Les deux tests de la spec.
3. **E2, formats mélangés.** Filtre "format" (trous, manches, longueur) pour Golf, Minigolf, Count-Up, Beer tap, Radar, Shanghai, avec les puces du score de départ.
4. **E3, égalités.** Pas de victoire comptée quand le meilleur score est partagé (Golf, Shanghai, Halve-It, Count-Up, Bob's 27). À confirmer par le propriétaire d'abord.
5. **Sessions d'un ami, points 5 et 6.** Écran limité au catalogue, alias `linked_to`.
6. **E4, tour annulé.** Compter 3 fléchettes pour un tour annulé saisi fléchette par fléchette. Décision du propriétaire sur la convention.
7. **Tests manquants** : meilleur = le moins pour Minigolf ; une stat de score pour chacun des jeux listés "aucun test" (au moins Halve-It, Bob's 27, Baseball, Beer tap, Radar, Football) ; E4.
8. **Manques à envisager** : Count-Up moyenne par volée ; Around the Clock le moins de volées ; Combat dégâts cumulés ; Minigolf trous réussis ; Shanghai nombre de Shanghai.
9. **E5.** Aucun changement tant que le propriétaire confirme la règle "une équipe compte pour chaque membre".

## État après le ticket 22

Corrigés (commit du ticket 22, branche v1.6) : E1, E2 (formats Golf, Minigolf, Count-Up, Beer tap, Radar, Shanghai), E3 (Golf, Shanghai, Halve-It, Count-Up, Bob's 27 ; Radar et Minigolf gardent leur règle écrite), E4 (règle du propriétaire : fléchettes lancées en saisie fléchette, 3 en total ; test + CONTEXT.md, pas de code). E5 gardé. Sessions d'ami : points 2, 3, 4 faits ; point 5 (écran limité au catalogue) non fait.
