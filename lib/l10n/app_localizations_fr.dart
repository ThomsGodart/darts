// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Darts';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSystem => 'Système';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonRename => 'Renommer';

  @override
  String get homeSettingsTooltip => 'Réglages';

  @override
  String get homeNewSession => 'Nouvelle session';

  @override
  String get homeResume => 'Reprendre la session';

  @override
  String get homeNothingToResume => 'Aucune session à reprendre';

  @override
  String get homeResumeCheckFailed =>
      'Impossible de vérifier une session en cours.';

  @override
  String get homeHistory => 'Historique';

  @override
  String get homeStats => 'Statistiques';

  @override
  String get homeJoin => 'Rejoindre une session';

  @override
  String get homeAbandonTitle => 'Une session est en cours';

  @override
  String get homeAbandonBody =>
      'La terminer pour en commencer une nouvelle ? Elle passera dans l’historique au lancement de la nouvelle partie.';

  @override
  String get homeAbandonConfirm => 'Terminer et commencer';

  @override
  String get homeStartGameFailed =>
      'Impossible de lancer la partie. Réessayez.';

  @override
  String get homeKeepFailed => 'Impossible de garder la session.';

  @override
  String get setupTitleNewSession => 'Nouvelle session';

  @override
  String get setupTitleNextGame => 'Partie suivante';

  @override
  String get setupTitleNewGame => 'Nouvelle partie';

  @override
  String get setupPlayersTitle => 'Joueurs';

  @override
  String get setupLoadFailed => 'Impossible de charger les joueurs.';

  @override
  String get setupNoPlayers => 'Aucun joueur — ajoutez-en un ci-dessous';

  @override
  String setupPlayerYou(String name) {
    return '$name (vous)';
  }

  @override
  String setupPlayerOptions(String name) {
    return 'Options de $name';
  }

  @override
  String get setupAddPlayerLabel => 'Ajouter un joueur';

  @override
  String get setupAddTooltip => 'Ajouter';

  @override
  String setupRemoveBot(String name) {
    return 'Retirer $name';
  }

  @override
  String get setupVirtualOpponent => 'Adversaire virtuel';

  @override
  String get setupOrderTitle => 'Ordre de jeu';

  @override
  String get setupOrderHint =>
      'Faites glisser la poignée, ou maintenez une ligne appuyée, pour changer l’ordre';

  @override
  String setupMovePlayer(String name) {
    return 'Déplacer $name';
  }

  @override
  String get setupTeamsTitle => 'Équipes';

  @override
  String get setupTeamsNone => 'Sans';

  @override
  String setupTeamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count équipes',
      one: '$count équipe',
    );
    return '$_temp0';
  }

  @override
  String setupTeamName(int number) {
    return 'Équipe $number';
  }

  @override
  String setupTeamSummary(int number, String name) {
    return 'Équipe $number : $name';
  }

  @override
  String get setupGameTitle => 'Partie';

  @override
  String get setupRandom => 'Aléatoire';

  @override
  String get setupRandomTooltip =>
      'Une partie et des règles au hasard, jouables par les joueurs choisis';

  @override
  String get setupCustomScore => 'Autre score…';

  @override
  String setupStartScoreValue(int score) {
    return 'Score de départ : $score';
  }

  @override
  String get setupDoubleIn => 'Double-in';

  @override
  String get setupDoubleInHint => 'Rien ne compte avant le premier double';

  @override
  String get setupCheckoutRate => 'Pourcentage de checkout';

  @override
  String get setupCheckoutRateHint =>
      'Demande les fléchettes tirées sur un double';

  @override
  String get setupLegsOne => '1 manche';

  @override
  String setupLegsFirstTo(int legs) {
    return '1er à $legs';
  }

  @override
  String get setupNoSets => 'Sans sets';

  @override
  String setupSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '$count set',
    );
    return '$_temp0';
  }

  @override
  String get setupCricketStandard => 'Standard';

  @override
  String get setupCricketCutThroat => 'Cut-Throat';

  @override
  String get setupCricketBoard => 'Saisie sur le tableau';

  @override
  String get setupCricketKeypad => 'Clavier fléchettes';

  @override
  String get setupShanghaiInstant => 'Shanghai instantané';

  @override
  String setupLives(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vies',
      one: '$count vie',
    );
    return '$_temp0';
  }

  @override
  String setupDoubles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doubles',
      one: '$count double',
    );
    return '$_temp0';
  }

  @override
  String setupHoles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trous',
      one: '$count trou',
    );
    return '$_temp0';
  }

  @override
  String get setupFinishOnBull => 'Finir par le bull';

  @override
  String setupRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manches',
      one: '$count manche',
    );
    return '$_temp0';
  }

  @override
  String setupPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pions',
      one: '$count pion',
    );
    return '$_temp0';
  }

  @override
  String get setupProblemEmptyTeam =>
      'Chaque équipe doit avoir au moins un joueur';

  @override
  String get setupProblemBotCannotPlay =>
      'L’adversaire virtuel ne joue qu’aux jeux saisis au total : X01, Count-Up, Hit and Beat, Puissances de deux';

  @override
  String setupProblemTooFewPlayers(String game, int count) {
    return '$game : au moins $count joueurs';
  }

  @override
  String setupProblemTooFewTeams(String game, int count) {
    return '$game : au moins $count équipes';
  }

  @override
  String setupProblemTooManyPlayers(String game, int count) {
    return '$game : $count joueurs au plus';
  }

  @override
  String setupProblemTooManyTeams(String game, int count) {
    return '$game : $count équipes au plus';
  }

  @override
  String get setupProblemRefused => 'Ces règles ne peuvent pas être jouées';

  @override
  String get setupNameEmpty => 'Le nom est vide';

  @override
  String get setupNameTaken => 'Ce nom est déjà pris';

  @override
  String setupRemoveTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get setupRemoveBody =>
      'S’il a déjà joué, il est archivé : ses parties restent lisibles.';

  @override
  String get setupBotLevelTitle => 'Niveau de l’adversaire';

  @override
  String setupBotAverage(int average) {
    return 'Moyenne $average';
  }

  @override
  String get setupStartScoreTitle => 'Score de départ';

  @override
  String get setupStartScoreHint => 'Par exemple 1001';

  @override
  String get setupStartScoreConfirm => 'Valider';

  @override
  String get setupRulesButton => 'Règles';

  @override
  String setupRulesTitle(String game) {
    return 'Règles · $game';
  }

  @override
  String get setupRulesGotIt => 'Compris';

  @override
  String get setupStart => 'Lancer la partie';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAccountTitle => 'Compte';

  @override
  String get settingsAccountSignIn => 'Se connecter';

  @override
  String get settingsAccountSignedOutHint =>
      'Historique et statistiques sur tous vos appareils';

  @override
  String get settingsAccountSignedInHint => 'Synchronisation, déconnexion';

  @override
  String get settingsGameScreenTitle => 'Écran de jeu';

  @override
  String get settingsPortraitLock => 'Verrouiller en portrait';

  @override
  String get settingsPortraitLockHint =>
      'L’écran de jeu ne passe plus en paysage quand le téléphone tourne';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get settingsPrivacyTitle => 'Confidentialité';

  @override
  String get settingsPrivacyLoadFailed =>
      'Impossible de charger la politique de confidentialité.';

  @override
  String get welcomeIntro =>
      'Connectez-vous pour retrouver votre historique et vos statistiques sur tous vos appareils.';

  @override
  String get welcomePlayOffline => 'Jouer hors ligne';

  @override
  String get welcomeOfflineNote =>
      'Tout reste sur cet appareil. Vous pourrez créer un compte plus tard, dans les réglages.';

  @override
  String get accountTitle => 'Compte';

  @override
  String get accountIntro =>
      'Avec un compte, votre historique et vos statistiques vous suivent sur tous vos appareils. Sans compte, tout reste sur cet appareil.';

  @override
  String get accountModeSignIn => 'Se connecter';

  @override
  String get accountModeSignUp => 'Créer un compte';

  @override
  String get accountSubmitSignUp => 'Créer mon compte';

  @override
  String get accountEmailLabel => 'Email';

  @override
  String get accountEmailInvalid => 'Saisissez une adresse email.';

  @override
  String get accountPasswordLabel => 'Mot de passe';

  @override
  String get accountPasswordHelper => 'Au moins 8 caractères';

  @override
  String get accountPasswordShow => 'Afficher le mot de passe';

  @override
  String get accountPasswordHide => 'Masquer le mot de passe';

  @override
  String get accountPasswordEmpty => 'Saisissez un mot de passe.';

  @override
  String get accountPasswordTooShort => 'Au moins 8 caractères.';

  @override
  String get accountForgotPassword => 'Mot de passe oublié ?';

  @override
  String get accountOr => 'ou';

  @override
  String get accountGoogle => 'Continuer avec Google';

  @override
  String accountConfirmationSent(String email) {
    return 'Un email de confirmation a été envoyé à $email. Ouvrez le lien, puis connectez-vous ici.';
  }

  @override
  String accountResetSent(String email) {
    return 'Si un compte existe pour $email, un lien pour choisir un nouveau mot de passe vient de lui être envoyé.';
  }

  @override
  String get accountResetTitle => 'Mot de passe oublié';

  @override
  String get accountResetHelper =>
      'Vous recevrez un lien pour en choisir un nouveau.';

  @override
  String get accountResetSend => 'Envoyer le lien';

  @override
  String get accountProblemWrongCredentials =>
      'Email ou mot de passe incorrect.';

  @override
  String get accountProblemEmailNotConfirmed =>
      'Confirmez d’abord votre adresse : ouvrez le lien reçu par email.';

  @override
  String get accountProblemEmailTaken =>
      'Un compte existe déjà pour cette adresse. Connectez-vous.';

  @override
  String get accountProblemWeakPassword =>
      'Mot de passe trop faible : au moins 8 caractères.';

  @override
  String get accountProblemInvalidEmail => 'Adresse email invalide.';

  @override
  String get accountProblemTooManyEmails =>
      'Trop de tentatives. Réessayez dans quelques minutes.';

  @override
  String get accountProblemNetwork =>
      'Connexion impossible. Vérifiez le réseau.';

  @override
  String get accountProblemServerNotReady =>
      'Le serveur des comptes n’est pas encore installé. Réessayez plus tard.';

  @override
  String get accountProblemUnknown => 'Une erreur est survenue. Réessayez.';

  @override
  String get accountSignedInTitle => 'Connecté';

  @override
  String get accountOwnPlayerTitle => 'Votre joueur';

  @override
  String get accountOwnPlayerWaiting => 'En attente de synchronisation…';

  @override
  String get accountOwnPlayerHint =>
      'Toujours dans la liste des joueurs, coché pour une nouvelle session.';

  @override
  String get accountSyncTitle => 'Synchronisation';

  @override
  String get accountSyncing => 'Synchronisation…';

  @override
  String get accountSyncServerNotReady =>
      'Le serveur des comptes n’est pas encore installé : rien n’a pu être synchronisé. Vos parties restent sur cet appareil.';

  @override
  String get accountSyncFailed =>
      'Dernière synchronisation échouée. Vos parties restent sur cet appareil et partiront à la prochaine.';

  @override
  String accountSyncedAt(String time) {
    return 'Synchronisé à $time';
  }

  @override
  String get accountSyncedAll =>
      'Historique et statistiques synchronisés avec votre compte.';

  @override
  String get accountSyncNow => 'Synchroniser maintenant';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutNote =>
      'Les parties jouées connecté restent dans votre compte et quittent cet appareil. Celles jouées sans compte restent ici.';

  @override
  String get accountDelete => 'Supprimer mon compte';

  @override
  String get accountSignOutBlockedTitle => 'Synchronisation impossible';

  @override
  String get accountSignOutBlockedBody =>
      'Les dernières parties de cet appareil ne sont pas encore dans votre compte. En vous déconnectant maintenant, elles seront perdues.';

  @override
  String get accountStaySignedIn => 'Rester connecté';

  @override
  String get accountSignOutAnyway => 'Se déconnecter quand même';

  @override
  String get accountDeleteTitle => 'Supprimer le compte ?';

  @override
  String get accountDeleteBody =>
      'Votre compte, et l’historique et les statistiques qu’il garde, seront effacés définitivement de nos serveurs. Cet appareil garde sa copie.';

  @override
  String get accountNewPasswordTitle => 'Nouveau mot de passe';

  @override
  String get accountNewPasswordLater => 'Plus tard';

  @override
  String get accountNewPasswordSave => 'Enregistrer';

  @override
  String get accountOwnNameTitle => 'Votre nom';

  @override
  String get accountOwnNameEmpty => 'Saisissez un nom.';

  @override
  String get accountOwnNameTaken => 'Un autre joueur porte déjà ce nom.';

  @override
  String get accountFallbackName => 'Moi';

  @override
  String get commonYes => 'Oui';

  @override
  String get kindX01 => 'X01';

  @override
  String get kindCricket => 'Cricket';

  @override
  String get kindShanghai => 'Shanghai';

  @override
  String get kindKiller => 'Killer';

  @override
  String get kindHalveIt => 'Halve-It';

  @override
  String get kindGolf => 'Golf';

  @override
  String get kindAroundTheClock => 'Tour de l’horloge';

  @override
  String get kindBobs27 => 'Bob’s 27';

  @override
  String get kindCountUp => 'Count-Up';

  @override
  String get kindBaseball => 'Baseball';

  @override
  String get kindHitAndBeat => 'Hit and Beat';

  @override
  String get kindPowersOfTwo => 'Puissances de deux';

  @override
  String get kindBeerTap => 'Tireuse à bière';

  @override
  String get kindCombat => 'Combat';

  @override
  String get kindRadar => 'Radar';

  @override
  String get kindMinigolf => 'Minigolf';

  @override
  String get kindFootball => 'Football';

  @override
  String get kindWarlord => 'Warlord';

  @override
  String get kindHorses => 'Petits chevaux';

  @override
  String configX01(int score, String outRule) {
    return '$score $outRule';
  }

  @override
  String configX01DoubleIn(int score, String outRule) {
    return '$score Double-in $outRule';
  }

  @override
  String get configOutStraight => 'Straight-out';

  @override
  String get configOutDouble => 'Double-out';

  @override
  String get configOutMaster => 'Master-out';

  @override
  String get configCutThroat => 'Cut-Throat';

  @override
  String get configNoInstant => 'sans instant';

  @override
  String configLives(int count) {
    return '${count}v';
  }

  @override
  String configKillerDoubles(int count) {
    return '${count}D';
  }

  @override
  String get configBull => 'bull';

  @override
  String get configMatchSetsHeading => 'Sets (manches)';

  @override
  String get configMatchLegsHeading => 'Manches';

  @override
  String gameMatchScore(String heading, String score) {
    return '$heading : $score';
  }

  @override
  String get gameSets => 'Sets';

  @override
  String get gameLegs => 'Manches';

  @override
  String get gameStatAverage => 'moy.';

  @override
  String get gameStatMax => 'max';

  @override
  String get gameStatPoints => 'pts';

  @override
  String get gameStatMpr => 'MPR';

  @override
  String get gameStatNumber => 'n°';

  @override
  String get gameStatLives => 'vies';

  @override
  String get gameStatStrokes => 'coups';

  @override
  String get gameStatTargets => 'cibles';

  @override
  String get gameStatRuns => 'runs';

  @override
  String get gameStatMissed => 'ratées';

  @override
  String get gameStatRemaining => 'reste';

  @override
  String get gameStatCountedVisits => 'tours comptés';

  @override
  String get gameStatBeers => 'bières';

  @override
  String get gameStatGlass => 'verre';

  @override
  String get gameStatSpilled => 'renversé';

  @override
  String get gameStatDamage => 'dégâts';

  @override
  String get gameStatHealed => 'soins';

  @override
  String get gameStatHolesSunk => 'trous rentrés';

  @override
  String get gameStatGoals => 'buts';

  @override
  String get gameStatOwnGoals => 'csc';

  @override
  String get gameStatTerritories => 'territoires';

  @override
  String get gameStatForts => 'forts';

  @override
  String get gameStatConquests => 'conquêtes';

  @override
  String get gameStatHome => 'rentrés';

  @override
  String get gameStatCaptures => 'captures';

  @override
  String get gameStatSessionAverage => 'moy. session';

  @override
  String get gameStatSessionMpr => 'MPR session';

  @override
  String gameLengthVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volées',
      one: '$count volée',
    );
    return '$_temp0';
  }

  @override
  String gameLengthDarts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fléchettes',
      one: '$count fléchette',
    );
    return '$_temp0';
  }

  @override
  String gameLengthRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '$count round',
    );
    return '$_temp0';
  }

  @override
  String get gameBust => 'BUST';

  @override
  String get gameOut => 'OUT';

  @override
  String get gameKiller => 'KILLER';

  @override
  String gameSummaryAverage(String average) {
    return 'moy. $average';
  }

  @override
  String gameSummaryDarts(int count) {
    return '$count fl.';
  }

  @override
  String get gameLastVisit => 'Dernière volée';

  @override
  String get boardBull => 'Bull';

  @override
  String get boardMiss => 'Raté';

  @override
  String get boardMissOrZero => '0 / raté';

  @override
  String get boardSingle => 'Simple';

  @override
  String get boardDouble => 'Double';

  @override
  String get boardTriple => 'Triple';

  @override
  String boardSingleOf(int number) {
    return 'Simple $number';
  }

  @override
  String boardDoubleOf(int number) {
    return 'Double $number';
  }

  @override
  String boardTripleOf(int number) {
    return 'Triple $number';
  }

  @override
  String get boardBullInner => 'Bull, 50';

  @override
  String get boardBullOuter => 'Bull extérieur, 25';

  @override
  String get boardNoMark => 'aucune marque';

  @override
  String boardMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marques',
      one: '$count marque',
    );
    return '$_temp0';
  }

  @override
  String get boardClosed => 'fermé';

  @override
  String boardCricketRound(int number) {
    return 'Round $number';
  }

  @override
  String get boardDartboardHint =>
      'Cible : touchez l’endroit où la fléchette est arrivée';

  @override
  String get boardEntryDarts => 'Fléchettes';

  @override
  String get boardEntryTarget => 'Cible';

  @override
  String get boardEntryTotal => 'Total';

  @override
  String boardTarget(String target) {
    return 'Cible $target';
  }

  @override
  String boardHole(int current, int total) {
    return 'Trou $current / $total';
  }

  @override
  String boardRound(int current, int total) {
    return 'Manche $current / $total';
  }

  @override
  String boardShanghaiNumber(int number) {
    return 'Chiffre $number';
  }

  @override
  String get boardKillerAssign => 'Attribution des chiffres';

  @override
  String get boardGolfHint =>
      'La dernière fléchette compte : D 1 · T 3 · S 4 · à côté 5';

  @override
  String boardGolfStop(String strokes) {
    return 'S’arrêter maintenant : $strokes';
  }

  @override
  String boardStrokes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups',
      one: '$count coup',
    );
    return '$_temp0';
  }

  @override
  String get boardHalveItHint => 'Une volée sans touche divise le score par 2';

  @override
  String get boardAroundDone => 'Tour bouclé';

  @override
  String get boardAroundHint => 'Dans l’ordre, n’importe quel anneau compte';

  @override
  String boardBobsHint(int score) {
    return 'Chaque touche : +$score · aucune touche : −$score';
  }

  @override
  String boardInning(int current, int total) {
    return 'Manche $current / $total';
  }

  @override
  String boardInningExtra(int number) {
    return 'Manche $number · prolongation';
  }

  @override
  String boardBaseballHint(int number) {
    return 'Sur le $number : simple 1 · double 2 · triple 3';
  }

  @override
  String get boardNewTarget => 'Nouvelle cible';

  @override
  String boardHitAndBeatSet(String name) {
    return '$name fixe la cible avec son total';
  }

  @override
  String boardHitAndBeatHint(int target) {
    return 'Faites $target ou plus, sinon une vie de moins';
  }

  @override
  String boardPowersTurn(int total) {
    return 'Tour : $total';
  }

  @override
  String get boardPowersHint =>
      'Un tour compte s’il fait 1, 2, 4, 8, 16, 32, 64 ou 128, sans dépasser ce qui reste';

  @override
  String boardBeerTapHint(int glass) {
    return 'Bières · verre en cours. Chaque fléchette verse son score en ml, verre de $glass ml';
  }

  @override
  String get boardCombatAssign => 'Choix des numéros';

  @override
  String boardCombatPick(String name) {
    return '$name choisit son numéro';
  }

  @override
  String get boardCombatHint =>
      'Numéro adverse : −1, −2, −3 · le vôtre : +1, +2, +3';

  @override
  String boardRadarHint(String spots) {
    return 'Cibles : $spots (1, 2 et 3 dégâts)';
  }

  @override
  String boardMinigolfIn(String name) {
    return '$name : balle rentrée';
  }

  @override
  String boardMinigolfAim(String name, String distance, int aim) {
    return '$name : trou à $distance m, visez le $aim · triple 1 m, simple 2 m, double 3 m';
  }

  @override
  String boardMinigolfPlayerIn(String name) {
    return '$name · rentrée';
  }

  @override
  String boardMinigolfPlayerDistance(String name, String distance) {
    return '$name · $distance m';
  }

  @override
  String get boardFootballGolden => 'Prolongation : le prochain but gagne';

  @override
  String get boardFootballCenter => 'Ballon au centre';

  @override
  String boardFootballBall(int distance, String name) {
    return 'Ballon à $distance du but de $name';
  }

  @override
  String boardFootballAttack(String name, int goal) {
    return '$name · attaque le $goal';
  }

  @override
  String get boardWarlordAssign => 'Choix des départs';

  @override
  String boardWarlordPick(String name) {
    return '$name choisit son numéro de départ';
  }

  @override
  String boardWarlordFort(int number) {
    return '$number (fort)';
  }

  @override
  String boardWarlordClaim(String numbers) {
    return 'À prendre : $numbers';
  }

  @override
  String boardWarlordAttack(String numbers) {
    return 'À attaquer (triple) : $numbers';
  }

  @override
  String get boardWarlordFortHint => 'Double sur un des vôtres : fort';

  @override
  String boardHorsesDice(int first, int second) {
    return 'Dés : $first et $second';
  }

  @override
  String get boardHorsesDone => 'Dés joués : fin de tour';

  @override
  String boardHorsesTouchOne(int first) {
    return 'Touchez le $first · le 6 sort un pion';
  }

  @override
  String boardHorsesTouchTwo(int first, int second) {
    return 'Touchez le $first ou le $second · le 6 sort un pion';
  }

  @override
  String boardHorsesSquare(int number) {
    return 'case $number';
  }

  @override
  String get gameInputUndo => 'Annuler la saisie';

  @override
  String get gameEndVisit => 'Fin de tour';

  @override
  String get gameBackToMenu => 'Retour au menu';

  @override
  String get gameShowKeyboard => 'Afficher le clavier';

  @override
  String get gameHideKeyboard => 'Masquer le clavier (mode écran)';

  @override
  String get gameShareSession => 'Partager la session';

  @override
  String get gameShareOffGuest =>
      'Connexion perdue : le score peut ne plus être à jour.';

  @override
  String get gameShareOffHost =>
      'Connexion perdue : les autres téléphones ne suivent plus.';

  @override
  String get gameFullscreen => 'Plein écran';

  @override
  String get gameFullscreenExit => 'Quitter le plein écran';

  @override
  String get gamePersistFailure =>
      'Sauvegarde interrompue — la reprise peut perdre les coups suivants.';

  @override
  String gameYourTurn(String name) {
    return 'À toi, $name !';
  }

  @override
  String get gameSharedSession => 'Session partagée';

  @override
  String get gameWaitingNext => 'En attente de la prochaine partie…';

  @override
  String get gameDeviceJoined => 'Un appareil a rejoint la session';

  @override
  String gameBotPlaying(String name) {
    return '$name joue…';
  }

  @override
  String get gameCancelTitle => 'Annuler la partie ?';

  @override
  String get gameCancelBody =>
      'Ce qui a été joué dans cette partie sera effacé. Vous revenez au choix des joueurs et du jeu.';

  @override
  String get gameCancelKeep => 'Continuer la partie';

  @override
  String get gameCancelConfirm => 'Annuler la partie';

  @override
  String get gameEndSessionTitle => 'Terminer la session ?';

  @override
  String get gameEndSessionBody => 'Elle passera dans l’historique.';

  @override
  String get gameEndSessionKeep => 'Continuer';

  @override
  String get gameEndSessionConfirm => 'Terminer';

  @override
  String gameInvalidScore(int score) {
    return 'Score invalide : $score';
  }

  @override
  String get gameFinishingMasterTitle =>
      'Dernière fléchette en double ou en triple ?';

  @override
  String get gameFinishingDoubleTitle => 'Dernière fléchette en double ?';

  @override
  String get gameFinishingBody => 'Sinon la volée est un bust.';

  @override
  String get gameFinishingNo => 'Non, bust';

  @override
  String get gameDoubleDartsTitle => 'Fléchettes sur un double ?';

  @override
  String get gameCheckoutDartsTitle => 'Combien de fléchettes ?';

  @override
  String gameThrows(String name) {
    return '$name lance';
  }

  @override
  String gameTeam(String name) {
    return 'Équipe $name';
  }

  @override
  String gameWinsGame(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'gagnent',
      one: 'gagne',
    );
    return '$name $_temp0 !';
  }

  @override
  String gameWinsLeg(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'gagnent',
      one: 'gagne',
    );
    return '$name $_temp0 la manche';
  }

  @override
  String gameWinsMatch(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'gagnent',
      one: 'gagne',
    );
    return '$name $_temp0 le match !';
  }

  @override
  String get gameNextLeg => 'Manche suivante';

  @override
  String get gameRematch => 'Rejouer';

  @override
  String get gameNextGame => 'Partie suivante';

  @override
  String get gameUndoCheckout => 'Annuler le checkout';

  @override
  String get gameUndoLastEntry => 'Annuler la dernière saisie';

  @override
  String get gameEndSession => 'Terminer la session';
}
