import '../session/session.dart';

/// The rules of a game played with [config], one statement per entry:
/// short sentences a first-time player can follow, with an example where
/// the scoring is not obvious.
List<String> gameRules(GameConfig config) => switch (config) {
  final X01Config config => [
    'Chaque joueur part de ${config.startScore} points. À son tour, il lance '
        '3 fléchettes et on retire leur total de son score.',
    'Le premier qui arrive exactement à 0 gagne.',
    ...switch (config.outRule) {
      OutRule.straight => [
        'On peut finir avec n’importe quelle fléchette.',
        'Si un tour fait descendre en dessous de 0, il est annulé : le '
            'joueur garde le score qu’il avait avant ce tour.',
      ],
      OutRule.double => [
        'Pour finir, la dernière fléchette doit être un double (l’anneau '
            'extérieur de la cible). Le plein centre compte comme un double.',
        'Exemple : il reste 40, il faut un double 20.',
        'Un tour est annulé s’il fait descendre en dessous de 0, s’il '
            'laisse exactement 1 point, ou s’il arrive à 0 sans finir sur un '
            'double. Le joueur garde alors le score qu’il avait avant ce tour.',
      ],
      OutRule.master => [
        'Pour finir, la dernière fléchette doit être un double ou un triple. '
            'Le plein centre compte comme un double.',
        'Exemple : il reste 57, un triple 19 finit la partie.',
        'Un tour est annulé s’il fait descendre en dessous de 0, s’il '
            'laisse exactement 1 point, ou s’il arrive à 0 sur un simple. Le '
            'joueur garde alors le score qu’il avait avant ce tour.',
      ],
    },
    if (config.doubleIn)
      'Double-in : les fléchettes d’un joueur ne comptent pas tant qu’il '
          'n’a pas touché un double.',
    if (config.legsToWin > 1)
      config.setsToWin > 1
          ? 'Match : le premier à ${config.legsToWin} manches gagne le set, '
                'le premier à ${config.setsToWin} sets gagne le match.'
          : 'Match : le premier à ${config.legsToWin} manches gagne.',
    if (config.isMatch) 'Le joueur qui commence change à chaque manche.',
  ],
  CricketConfig(:final variant) => [
    'On ne joue que sur 7 numéros : 20, 19, 18, 17, 16, 15 et le centre de '
        'la cible (bull).',
    'Une fléchette dans un de ces numéros lui donne des marques : 1 pour un '
        'simple, 2 pour un double, 3 pour un triple. Au centre : 1 pour '
        'l’anneau, 2 pour le plein centre.',
    'Un numéro est fermé quand un joueur y a 3 marques.',
    ...switch (variant) {
      CricketVariant.standard => [
        'Quand vous avez fermé un numéro, chaque marque en plus dessus vous '
            'rapporte sa valeur en points (25 pour le centre), tant qu’au '
            'moins un adversaire ne l’a pas fermé.',
        'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 '
            'vous rapporte 60 points.',
        'Un numéro fermé par tout le monde ne rapporte plus rien.',
        'Pour gagner, il faut avoir fermé les 7 numéros et avoir au moins '
            'autant de points que chaque adversaire. Si vous avez tout fermé '
            'en étant derrière aux points, il faut continuer à marquer.',
      ],
      CricketVariant.cutThroat => [
        'Quand vous avez fermé un numéro, chaque marque en plus dessus donne '
            'sa valeur en points (25 pour le centre) à chaque adversaire qui '
            'ne l’a pas fermé. Les points sont une pénalité.',
        'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 '
            'lui donne 60 points.',
        'Un numéro fermé par tout le monde ne donne plus rien.',
        'Pour gagner, il faut avoir fermé les 7 numéros et avoir au plus '
            'autant de points que chaque adversaire. Si vous avez tout fermé '
            'en ayant plus de points qu’un autre, il faut continuer à lui en '
            'donner.',
      ],
    },
  ],
  ShanghaiConfig(:final length, :final instantShanghai) => [
    'La partie se joue en ${length.numbers.length} manches, une par numéro, '
        'du ${length.numbers.first} au ${length.numbers.last} dans l’ordre.',
    'À chaque manche, chacun lance 3 fléchettes. Seules celles dans le '
        'numéro de la manche comptent : un simple vaut le numéro, un double '
        '2 fois le numéro, un triple 3 fois.',
    'Exemple : à la manche du 5, un simple vaut 5 points, un double 10, un '
        'triple 15. Une fléchette ailleurs vaut 0.',
    if (instantShanghai)
      'Shanghai : un joueur qui met un simple, un double et un triple du '
          'numéro dans le même tour gagne la partie immédiatement.',
    'Après la dernière manche, le plus de points gagne.',
  ],
  KillerConfig(:final lives, :final doublesToKiller) => [
    'Il faut au moins $minKillerPlayers joueurs. Chacun choisit un numéro de '
        '1 à 20 et part avec $lives vies.',
    'Seuls les doubles comptent : l’anneau extérieur de la cible.',
    doublesToKiller == 1
        ? 'Pour devenir Killer, il faut toucher le double de son propre '
              'numéro.'
        : 'Pour devenir Killer, il faut toucher $doublesToKiller fois le '
              'double de son propre numéro.',
    'Un Killer enlève une vie à un adversaire chaque fois qu’il touche le '
        'double du numéro de cet adversaire.',
    'Tant qu’on n’est pas Killer, on ne peut enlever de vie à personne.',
    'Attention : un Killer qui touche le double de son propre numéro perd '
        'lui-même une vie.',
    'À 0 vie, un joueur est éliminé. Le dernier en vie gagne.',
  ],
  HalveItConfig() => [
    'Tout le monde part de $halveItStartScore.',
    'Il y a ${halveItTargets.length} manches, chacune avec sa cible, dans cet '
        'ordre : 20, 16, double 7, 14, triple 10, 17, puis le centre.',
    'À chaque manche, chacun lance 3 fléchettes sur la cible. Chaque '
        'fléchette dedans ajoute sa valeur au score.',
    'Sur 20, 16, 14 et 17, tout le numéro compte : un double 20 vaut 40. '
        'Sur « double 7 », seul le double compte (14 points) ; sur '
        '« triple 10 », seul le triple (30 points). Au centre : 25 pour '
        'l’anneau, 50 pour le plein centre.',
    'Si aucune des 3 fléchettes ne touche la cible, le score du joueur est '
        'divisé par 2, arrondi au-dessus : 45 devient 23.',
    'Après le centre, le plus de points gagne.',
  ],
  GolfConfig(:final holes) => [
    'On joue $holes trous. Le trou 1 se joue sur le numéro 1, le trou 2 sur '
        'le 2, et ainsi de suite.',
    'À chaque trou, un joueur a jusqu’à 3 fléchettes. Il peut s’arrêter '
        'après n’importe laquelle : seule la dernière lancée compte, même si '
        'elle est moins bonne que les précédentes.',
    'La dernière fléchette donne le nombre de coups : dans le double du '
        'numéro, 1 coup ; dans le triple, 3 coups ; dans un simple, 4 coups ; '
        'à côté du numéro, $golfMissStrokes coups.',
    'Après le dernier trou, le moins de coups gagne.',
  ],
  AroundTheClockConfig(:final finishOnBull) => [
    'Il faut toucher les numéros 1, 2, 3… jusqu’à 20, dans l’ordre'
        '${finishOnBull ? ', puis le centre de la cible' : ''}.',
    'On vise le même numéro tant qu’on ne l’a pas touché. Simple, double ou '
        'triple, peu importe : une fléchette dedans valide le numéro.',
    'Dès qu’un numéro est touché, on vise le suivant, même au milieu de son '
        'tour de 3 fléchettes.',
    'Le premier arrivé au bout gagne tout de suite.',
  ],
  Bobs27Config() => [
    'Tout le monde part de $bobs27StartScore points.',
    'Il y a ${bobs27Targets.length} manches : double 1, double 2… jusqu’au '
        'double 20, puis le plein centre. À chaque manche, chacun lance 3 '
        'fléchettes sur le double de la manche.',
    'Chaque fléchette dans le double ajoute sa valeur. Exemple au double 6 : '
        'une fléchette dedans donne 12 points, deux en donnent 24.',
    'Si aucune des 3 fléchettes n’est dedans, on retire la valeur du double '
        'une seule fois : 12 points en moins au double 6.',
    'Au plein centre, chaque fléchette dedans donne 50 points ; aucune, 50 '
        'points en moins.',
    'Un joueur qui tombe à 0 ou moins est éliminé.',
    'Après le centre, le plus haut score gagne. Si tout le monde est '
        'éliminé avant, le dernier éliminé gagne.',
  ],
  CountUpConfig(:final rounds) => [
    'Tout le monde part de 0.',
    'On joue $rounds manches. À chaque manche, chacun lance 3 fléchettes et '
        'ajoute leur total à son score.',
    'Chaque fléchette vaut ce qu’elle touche : un triple 20 vaut 60, '
        'l’anneau du centre 25, le plein centre 50.',
    'Après la dernière manche, le plus gros total gagne.',
  ],
  BaseballConfig() => [
    'On joue $baseballInnings manches. La manche 1 se joue sur le numéro 1, '
        'la manche 2 sur le 2, et ainsi de suite.',
    'À chaque manche, chacun lance 3 fléchettes. Dans le numéro de la '
        'manche, un simple donne 1 point (un « run »), un double 2, un '
        'triple 3. Une fléchette ailleurs ne donne rien.',
    'Après la manche $baseballInnings, le plus de runs gagne.',
    'S’il y a égalité en tête, on joue une manche de plus sur le numéro '
        'suivant (10, puis 11…) jusqu’à ce que quelqu’un soit devant, au '
        'plus tard au $baseballLastInning.',
  ],
  HitAndBeatConfig(:final lives) => [
    'Il faut au moins 2 joueurs. Chacun commence avec $lives vies.',
    'Le premier joueur lance 3 fléchettes : son total devient la cible.',
    'Le suivant doit faire au moins autant. S’il y arrive, son total devient '
        'la nouvelle cible pour le joueur d’après.',
    'S’il fait moins, il perd une vie, et le joueur suivant fixe une '
        'nouvelle cible avec son propre total.',
    'Exemple : Ana fait 45, Bob doit faire 45 ou plus. Il fait 60 : Carla '
        'doit faire 60 ou plus.',
    'Un joueur sans vie est éliminé. Le dernier joueur qui a encore des vies '
        'gagne.',
  ],
  PowersOfTwoConfig(:final start) => [
    'Chaque joueur part de $start et doit descendre exactement à 0.',
    'À son tour, il lance 3 fléchettes. Leur total n’est retiré que si c’est '
        'une puissance de deux : 1, 2, 4, 8, 16, 32, 64 ou 128.',
    'Exemple : 32 est retiré, 30 ne compte pas.',
    'Un total plus grand que ce qui reste ne compte pas non plus.',
    'Le premier à arriver exactement à 0 gagne.',
  ],
  BeerTapConfig(:final rounds) => [
    'Chaque fléchette verse son score en millilitres dans un verre de '
        '$beerGlass ml : un triple 20 verse 60 ml, le plein centre 50 ml.',
    'Quand le verre atteint $beerGlass ml, c’est une bière, et on commence '
        'un verre vide.',
    'Ce qui dépasse le bord est renversé : il ne passe pas dans le verre '
        'suivant. Exemple : à 480 ml, un triple 20 donne une bière et '
        'renverse 40 ml.',
    'On joue $rounds manches de 3 fléchettes.',
    'Après la dernière manche, le plus de bières gagne. À égalité, le verre '
        'le plus plein l’emporte.',
  ],
  CombatConfig(:final lives) => [
    'Il faut au moins 2 joueurs. Chacun choisit un numéro de 1 à 20, '
        'différent des autres, et commence avec $lives vies.',
    'Toucher le numéro d’un adversaire lui enlève des vies : 1 pour un '
        'simple, 2 pour un double, 3 pour un triple.',
    'Toucher son propre numéro redonne autant de vies, sans dépasser $lives. '
        'Un numéro que personne n’a choisi ne fait rien.',
    'Exemple : Ana a le 20, Bob le 19. Ana touche un double 19 : Bob perd 2 '
        'vies. Bob touche un simple 19 : il en regagne 1.',
    'Un joueur sans vie est éliminé et son numéro ne compte plus. Le dernier '
        'debout gagne, dès la fléchette qui élimine l’avant-dernier.',
  ],
  RadarConfig(:final rounds) => [
    'À chaque manche, le radar désigne trois cibles, les mêmes pour tous : '
        'un simple, un double et un triple, sur trois numéros différents.',
    'Chaque fléchette dans une cible fait des dégâts : 1 pour le simple, 2 '
        'pour le double, 3 pour le triple. Ailleurs, rien. Exemple : si le '
        'radar montre 7, D12 et T3, un triple 3 fait 3 dégâts, un simple 12 '
        'aucun.',
    'Une même cible peut être touchée plusieurs fois dans la manche.',
    'Les cibles changent à chaque manche, tirées au hasard au lancement de '
        'la partie. On joue $rounds manches de 3 fléchettes.',
    'Après la dernière manche, le plus de dégâts gagne. À égalité, le '
        'premier dans l’ordre de jeu l’emporte.',
  ],
  MinigolfConfig(:final holes) => [
    'Le parcours compte $holes trous. Chaque balle part du départ ; l’écran '
        'dit à quelle distance est le trou et quel numéro viser.',
    'Chaque fléchette est un coup. Le numéro touché donne la direction, '
        'comme une boussole : le 20 vers le haut, le 6 à droite, le 3 vers le '
        'bas, le 11 à gauche.',
    'L’anneau donne la longueur : triple 1 m, simple 2 m, double 3 m. Une '
        'balle qui s’arrête à 50 cm du trou ou moins tombe dedans.',
    'Exemple : le trou est 4 m plus haut. Un double 20 (3 m) puis un triple '
        '20 (1 m) rentrent la balle ; un double 20 puis un simple 20 la font '
        'passer 1 m trop loin.',
    'Le centre (25 ou 50) est un putt : il rentre la balle si elle est à 2 m '
        'du trou ou moins, sinon elle ne bouge pas. Une fléchette ratée compte '
        'un coup.',
    'Chacun joue le trou à son tour, une volée à la fois, jusqu’à ce que '
        'tout le monde ait fini. Une volée arrêtée avant 3 fléchettes compte '
        'quand même 3 coups, sauf si la balle est rentrée.',
    'Après $minigolfVisitsPerHole volées sur un trou, une balle pas rentrée '
        'compte $minigolfMaxStrokes coups.',
    'Après le dernier trou, le moins de coups gagne. À égalité, le premier '
        'dans l’ordre de jeu l’emporte.',
  ],
  FootballConfig(:final rounds) => [
    'Deux joueurs ou deux équipes. Le ballon part du centre du terrain, à '
        '$footballGoal cases de chaque but.',
    'Le premier camp attaque vers le haut de la cible (le 20), le second '
        'vers le bas (le 3).',
    'Une fléchette dans la moitié haute (14, 9, 12, 5, 20, 1, 18, 4, 13) '
        'pousse le ballon vers le haut ; dans la moitié basse (10, 15, 2, 17, '
        '3, 19, 7, 16, 8), vers le bas. Le 6 et le 11 ne le bougent pas.',
    'Un simple le pousse d’une case, un double de deux, un triple de trois. '
        'Le centre le pousse vers le but que vous attaquez : 1 case pour le '
        '25, 2 pour le 50.',
    'Un ballon qui atteint un but marque pour le camp qui attaque ce but, '
        'même poussé par l’adversaire (but contre son camp). Il revient alors '
        'au centre.',
    'Exemple : le premier camp fait triple 20 puis triple 5 : le ballon '
        'avance de 6 cases, c’est but.',
    'Après $rounds manches, le plus de buts gagne. À égalité, on continue : '
        'le prochain but gagne.',
  ],
  WarlordConfig(:final rounds) => [
    'Il faut au moins 2 joueurs. Chacun choisit d’abord un numéro de départ, '
        'son premier territoire.',
    'Les voisins d’un numéro sont les deux numéros à côté sur la cible : le '
        '20 est entre le 5 et le 1.',
    'N’importe quelle fléchette sur un numéro libre, voisin d’un de vos '
        'territoires, le prend.',
    'Un double sur un de vos territoires le fortifie.',
    'Un triple sur le territoire d’un adversaire, voisin d’un des vôtres, le '
        'prend. S’il est fortifié, un premier triple casse la fortification, '
        'un second le prend.',
    'Tout autre coup ne fait rien, le centre compris. Exemple : Ana tient le '
        '20. Un simple 1 lui donne le 1, puis un simple 18 le 18. Un 6 ne fait '
        'rien : il n’est voisin d’aucun de ses territoires.',
    'Un joueur sans territoire est éliminé.',
    'On gagne tout de suite avec $warlordMajority territoires, ou en restant '
        'seul. Sinon, après $rounds manches, le plus de territoires gagne, '
        'puis le plus de fortifications, puis le premier dans l’ordre de jeu.',
  ],
  HorsesConfig(:final pieces) => [
    'De 2 à 4 joueurs, avec $pieces pions chacun, tous à l’écurie au départ.',
    'La piste fait le tour de la cible en $horsesTrack cases ; chaque joueur '
        'part d’un endroit différent.',
    'À chaque volée, l’écran lance deux dés. Une fléchette sur un numéro égal '
        'à un dé joue ce dé ; simple, double ou triple, c’est pareil. Chaque '
        'dé ne se joue qu’une fois.',
    'Un 6 sort un pion de l’écurie s’il en reste. Sinon, le dé fait avancer '
        'votre pion le plus avancé d’autant de cases. Sans pion sur la piste, '
        'un autre dé ne fait rien.',
    'Un pion qui dépasse la dernière case est rentré.',
    'Un pion qui s’arrête sur la case d’un pion adverse le renvoie à son '
        'écurie.',
    'Exemple : les dés font 6 et 3. Un simple 6 sort un pion, puis un triple '
        '3 le fait avancer de 3 cases. Un 5 ne fait rien.',
    'Le premier à rentrer ses $pieces pions gagne.',
  ],
};
