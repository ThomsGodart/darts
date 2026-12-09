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
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeSystem => 'Système';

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
  String get homeResume => 'Reprendre';

  @override
  String get homeResumeCardTitle => 'Session en cours';

  @override
  String get homeFirstLaunch => 'Vos parties apparaîtront ici';

  @override
  String get homeLastSessions => 'Dernières sessions';

  @override
  String get navPlay => 'Jouer';

  @override
  String get navHistory => 'Historique';

  @override
  String get navStats => 'Stats';

  @override
  String get homeResumeCheckFailed =>
      'Impossible de vérifier une session en cours.';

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
  String get setupPlayersTitle => 'Joueurs';

  @override
  String get setupStepGame => 'Jeu';

  @override
  String get setupStepRules => 'Règles';

  @override
  String setupStepCount(int step) {
    return '$step/3';
  }

  @override
  String setupNext(int count) {
    return 'Suivant ($count)';
  }

  @override
  String get setupNextNeedPlayer => 'Choisissez au moins un joueur';

  @override
  String get setupLoadRetry => 'Réessayer';

  @override
  String get setupRandomNone => 'Aucun jeu affiché ne convient à ces joueurs';

  @override
  String get setupLoadFailed => 'Impossible de charger les joueurs.';

  @override
  String get setupNoPlayers => 'Aucun joueur — ajoutez-en un ci-dessous';

  @override
  String get setupSectionFriends => 'Amis';

  @override
  String get setupSectionRecent => 'Récents';

  @override
  String setupSectionOthers(int count) {
    return 'Autres joueurs ($count)';
  }

  @override
  String get setupSearchLabel => 'Chercher un joueur';

  @override
  String get setupSearchNone => 'Aucun joueur trouvé';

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
  String get setupRandom => 'Aléatoire';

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
  String get setupHasAccount => 'A un compte';

  @override
  String get setupNameEmpty => 'Le nom est vide';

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
  String get setupRulesButton => 'Règles du jeu';

  @override
  String setupRulesTitle(String game) {
    return 'Règles · $game';
  }

  @override
  String get setupRulesGotIt => 'Compris';

  @override
  String get setupStart => 'Commencer';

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
  String get settingsPlayTitle => 'Partie';

  @override
  String get settingsX01Entry => 'Saisie des scores (X01)';

  @override
  String get settingsX01EntryHint =>
      'Le choix fait pendant une partie ne change pas ce réglage';

  @override
  String get settingsCricketEntry => 'Saisie au Cricket';

  @override
  String get settingsCricketEntryKeyboard => 'Clavier';

  @override
  String get settingsX01Defaults => 'Règles X01 par défaut';

  @override
  String get settingsCheckoutHints => 'Suggestions de sortie';

  @override
  String get settingsCheckoutHintsHint =>
      'Propose comment finir sur le tableau des scores';

  @override
  String get settingsHaptic => 'Vibration à chaque lancer';

  @override
  String get settingsKeepScreenOn => 'Écran toujours allumé';

  @override
  String get settingsBoardEntry => 'Saisie sur la cible';

  @override
  String get settingsBoardEntryHint =>
      'Ajoute « Cible » au choix de saisie en partie';

  @override
  String get settingsConfirmGameEnd => 'Confirmer avant de terminer la session';

  @override
  String get settingsInputSide => 'Côté des boutons';

  @override
  String get settingsInputSideHint =>
      'Écran en paysage : les boutons passent d’un côté à l’autre';

  @override
  String get settingsInputSideRight => 'Droite';

  @override
  String get settingsInputSideLeft => 'Gauche';

  @override
  String get settingsVisibleGames => 'Jeux affichés';

  @override
  String settingsVisibleGamesSummary(int shown, int total) {
    return '$shown sur $total';
  }

  @override
  String get settingsVisibleGamesHint =>
      'Seuls les jeux cochés sont proposés au choix du jeu et à Aléatoire. Au moins un jeu doit rester affiché.';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get settingsHelpTitle => 'Aide';

  @override
  String get settingsReportBug => 'Signaler un bug';

  @override
  String get settingsRequestFeature => 'Proposer une fonctionnalité';

  @override
  String settingsLinkFailed(String url) {
    return 'Impossible d’ouvrir $url';
  }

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
  String get accountPasswordHelper =>
      '8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole';

  @override
  String get accountPasswordShow => 'Afficher le mot de passe';

  @override
  String get accountPasswordHide => 'Masquer le mot de passe';

  @override
  String get accountPasswordEmpty => 'Saisissez un mot de passe.';

  @override
  String get accountPasswordWeak =>
      '8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole.';

  @override
  String get accountForgotPassword => 'Mot de passe oublié ?';

  @override
  String get accountOr => 'ou';

  @override
  String get accountGoogle => 'Continuer avec Google';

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
      'Mot de passe trop faible : 8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole.';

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
  String get accountOwnPlayerWaiting => 'En attente de synchronisation…';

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
      'Votre compte, et l’historique et les statistiques qu’il garde, seront effacés définitivement de nos serveurs. Cet appareil garde sa copie. Les sessions déjà partagées avec des amis restent visibles pour eux, en lecture seule, avec les noms et les scores que vous avez saisis.';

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
  String get keypadOk => 'OK';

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
  String boardCricketMpr(String mpr) {
    return 'MPR $mpr';
  }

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
  String get gameTie => 'Égalité';

  @override
  String gameTieShared(String names) {
    return 'Victoire partagée : $names';
  }

  @override
  String get gameNextLeg => 'Manche suivante';

  @override
  String get gameRematch => 'Revanche';

  @override
  String get gameNextGame => 'Autre jeu';

  @override
  String get gameUndoCheckout => 'Annuler le checkout';

  @override
  String get gameUndoLastEntry => 'Annuler la dernière saisie';

  @override
  String get gameEndSession => 'Terminer la session';

  @override
  String rulesX01Start(int startScore) {
    return 'Chaque joueur part de $startScore points. À son tour, il lance 3 fléchettes et on retire leur total de son score.';
  }

  @override
  String get rulesX01Win => 'Le premier qui arrive exactement à 0 gagne.';

  @override
  String get rulesX01StraightOut =>
      'On peut finir avec n’importe quelle fléchette.';

  @override
  String get rulesX01StraightBust =>
      'Si un tour fait descendre en dessous de 0, il est annulé : le joueur garde le score qu’il avait avant ce tour.';

  @override
  String get rulesX01DoubleOut =>
      'Pour finir, la dernière fléchette doit être un double (l’anneau extérieur de la cible). Le plein centre compte comme un double.';

  @override
  String get rulesX01DoubleOutExample =>
      'Exemple : il reste 40, il faut un double 20.';

  @override
  String get rulesX01DoubleOutBust =>
      'Un tour est annulé s’il fait descendre en dessous de 0, s’il laisse exactement 1 point, ou s’il arrive à 0 sans finir sur un double. Le joueur garde alors le score qu’il avait avant ce tour.';

  @override
  String get rulesX01MasterOut =>
      'Pour finir, la dernière fléchette doit être un double ou un triple. Le plein centre compte comme un double.';

  @override
  String get rulesX01MasterOutExample =>
      'Exemple : il reste 57, un triple 19 finit la partie.';

  @override
  String get rulesX01MasterOutBust =>
      'Un tour est annulé s’il fait descendre en dessous de 0, s’il laisse exactement 1 point, ou s’il arrive à 0 sur un simple. Le joueur garde alors le score qu’il avait avant ce tour.';

  @override
  String get rulesX01DoubleIn =>
      'Double-in : les fléchettes d’un joueur ne comptent pas tant qu’il n’a pas touché un double.';

  @override
  String rulesX01MatchSets(int legs, int sets) {
    return 'Match : le premier à $legs manches gagne le set, le premier à $sets sets gagne le match.';
  }

  @override
  String rulesX01MatchLegs(int legs) {
    return 'Match : le premier à $legs manches gagne.';
  }

  @override
  String get rulesX01LegStarter =>
      'Le joueur qui commence change à chaque manche.';

  @override
  String get rulesCricketNumbers =>
      'On ne joue que sur 7 numéros : 20, 19, 18, 17, 16, 15 et le centre de la cible (bull).';

  @override
  String get rulesCricketMarks =>
      'Une fléchette dans un de ces numéros lui donne des marques : 1 pour un simple, 2 pour un double, 3 pour un triple. Au centre : 1 pour l’anneau, 2 pour le plein centre.';

  @override
  String get rulesCricketClosed =>
      'Un numéro est fermé quand un joueur y a 3 marques.';

  @override
  String get rulesCricketStdScoring =>
      'Quand vous avez fermé un numéro, chaque marque en plus dessus vous rapporte sa valeur en points (25 pour le centre), tant qu’au moins un adversaire ne l’a pas fermé.';

  @override
  String get rulesCricketStdExample =>
      'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 vous rapporte 60 points.';

  @override
  String get rulesCricketStdDead =>
      'Un numéro fermé par tout le monde ne rapporte plus rien.';

  @override
  String get rulesCricketStdWin =>
      'Pour gagner, il faut avoir fermé les 7 numéros et avoir au moins autant de points que chaque adversaire. Si vous avez tout fermé en étant derrière aux points, il faut continuer à marquer.';

  @override
  String get rulesCricketCutScoring =>
      'Quand vous avez fermé un numéro, chaque marque en plus dessus donne sa valeur en points (25 pour le centre) à chaque adversaire qui ne l’a pas fermé. Les points sont une pénalité.';

  @override
  String get rulesCricketCutExample =>
      'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 lui donne 60 points.';

  @override
  String get rulesCricketCutDead =>
      'Un numéro fermé par tout le monde ne donne plus rien.';

  @override
  String get rulesCricketCutWin =>
      'Pour gagner, il faut avoir fermé les 7 numéros et avoir au plus autant de points que chaque adversaire. Si vous avez tout fermé en ayant plus de points qu’un autre, il faut continuer à lui en donner.';

  @override
  String rulesShanghaiRounds(int count, int first, int last) {
    return 'La partie se joue en $count manches, une par numéro, du $first au $last dans l’ordre.';
  }

  @override
  String get rulesShanghaiDarts =>
      'À chaque manche, chacun lance 3 fléchettes. Seules celles dans le numéro de la manche comptent : un simple vaut le numéro, un double 2 fois le numéro, un triple 3 fois.';

  @override
  String get rulesShanghaiExample =>
      'Exemple : à la manche du 5, un simple vaut 5 points, un double 10, un triple 15. Une fléchette ailleurs vaut 0.';

  @override
  String get rulesShanghaiInstant =>
      'Shanghai : un joueur qui met un simple, un double et un triple du numéro dans le même tour gagne la partie immédiatement.';

  @override
  String get rulesShanghaiEnd =>
      'Après la dernière manche, le plus de points gagne.';

  @override
  String rulesKillerSetup(int min, int lives) {
    return 'Il faut au moins $min joueurs. Chacun choisit un numéro de 1 à 20 et part avec $lives vies.';
  }

  @override
  String get rulesKillerDoubles =>
      'Seuls les doubles comptent : l’anneau extérieur de la cible.';

  @override
  String get rulesKillerBecomeOne =>
      'Pour devenir Killer, il faut toucher le double de son propre numéro.';

  @override
  String rulesKillerBecomeMany(int count) {
    return 'Pour devenir Killer, il faut toucher $count fois le double de son propre numéro.';
  }

  @override
  String get rulesKillerTakes =>
      'Un Killer enlève une vie à un adversaire chaque fois qu’il touche le double du numéro de cet adversaire.';

  @override
  String get rulesKillerNotYet =>
      'Tant qu’on n’est pas Killer, on ne peut enlever de vie à personne.';

  @override
  String get rulesKillerSelf =>
      'Attention : un Killer qui touche le double de son propre numéro perd lui-même une vie.';

  @override
  String get rulesKillerEnd =>
      'À 0 vie, un joueur est éliminé. Le dernier en vie gagne.';

  @override
  String rulesHalveItStart(int score) {
    return 'Tout le monde part de $score.';
  }

  @override
  String rulesHalveItRounds(int count) {
    return 'Il y a $count manches, chacune avec sa cible, dans cet ordre : 20, 16, double 7, 14, triple 10, 17, puis le centre.';
  }

  @override
  String get rulesHalveItDarts =>
      'À chaque manche, chacun lance 3 fléchettes sur la cible. Chaque fléchette dedans ajoute sa valeur au score.';

  @override
  String get rulesHalveItValues =>
      'Sur 20, 16, 14 et 17, tout le numéro compte : un double 20 vaut 40. Sur « double 7 », seul le double compte (14 points) ; sur « triple 10 », seul le triple (30 points). Au centre : 25 pour l’anneau, 50 pour le plein centre.';

  @override
  String get rulesHalveItHalve =>
      'Si aucune des 3 fléchettes ne touche la cible, le score du joueur est divisé par 2, arrondi au-dessus : 45 devient 23.';

  @override
  String get rulesHalveItEnd => 'Après le centre, le plus de points gagne.';

  @override
  String rulesGolfHoles(int holes) {
    return 'On joue $holes trous. Le trou 1 se joue sur le numéro 1, le trou 2 sur le 2, et ainsi de suite.';
  }

  @override
  String get rulesGolfDarts =>
      'À chaque trou, un joueur a jusqu’à 3 fléchettes. Il peut s’arrêter après n’importe laquelle : seule la dernière lancée compte, même si elle est moins bonne que les précédentes.';

  @override
  String rulesGolfStrokes(int miss) {
    return 'La dernière fléchette donne le nombre de coups : dans le double du numéro, 1 coup ; dans le triple, 3 coups ; dans un simple, 4 coups ; à côté du numéro, $miss coups.';
  }

  @override
  String get rulesGolfEnd => 'Après le dernier trou, le moins de coups gagne.';

  @override
  String get rulesClockOrder =>
      'Il faut toucher les numéros 1, 2, 3… jusqu’à 20, dans l’ordre.';

  @override
  String get rulesClockOrderBull =>
      'Il faut toucher les numéros 1, 2, 3… jusqu’à 20, dans l’ordre, puis le centre de la cible.';

  @override
  String get rulesClockAim =>
      'On vise le même numéro tant qu’on ne l’a pas touché. Simple, double ou triple, peu importe : une fléchette dedans valide le numéro.';

  @override
  String get rulesClockNext =>
      'Dès qu’un numéro est touché, on vise le suivant, même au milieu de son tour de 3 fléchettes.';

  @override
  String get rulesClockWin => 'Le premier arrivé au bout gagne tout de suite.';

  @override
  String rulesBobsStart(int score) {
    return 'Tout le monde part de $score points.';
  }

  @override
  String rulesBobsRounds(int count) {
    return 'Il y a $count manches : double 1, double 2… jusqu’au double 20, puis le plein centre. À chaque manche, chacun lance 3 fléchettes sur le double de la manche.';
  }

  @override
  String get rulesBobsHit =>
      'Chaque fléchette dans le double ajoute sa valeur. Exemple au double 6 : une fléchette dedans donne 12 points, deux en donnent 24.';

  @override
  String get rulesBobsMiss =>
      'Si aucune des 3 fléchettes n’est dedans, on retire la valeur du double une seule fois : 12 points en moins au double 6.';

  @override
  String get rulesBobsBull =>
      'Au plein centre, chaque fléchette dedans donne 50 points ; aucune, 50 points en moins.';

  @override
  String get rulesBobsOut => 'Un joueur qui tombe à 0 ou moins est éliminé.';

  @override
  String get rulesBobsEnd =>
      'Après le centre, le plus haut score gagne. Si tout le monde est éliminé avant, le dernier éliminé gagne.';

  @override
  String get rulesCountUpStart => 'Tout le monde part de 0.';

  @override
  String rulesCountUpRounds(int rounds) {
    return 'On joue $rounds manches. À chaque manche, chacun lance 3 fléchettes et ajoute leur total à son score.';
  }

  @override
  String get rulesCountUpValue =>
      'Chaque fléchette vaut ce qu’elle touche : un triple 20 vaut 60, l’anneau du centre 25, le plein centre 50.';

  @override
  String get rulesCountUpEnd =>
      'Après la dernière manche, le plus gros total gagne.';

  @override
  String rulesBaseballInnings(int count) {
    return 'On joue $count manches. La manche 1 se joue sur le numéro 1, la manche 2 sur le 2, et ainsi de suite.';
  }

  @override
  String get rulesBaseballRuns =>
      'À chaque manche, chacun lance 3 fléchettes. Dans le numéro de la manche, un simple donne 1 point (un « run »), un double 2, un triple 3. Une fléchette ailleurs ne donne rien.';

  @override
  String rulesBaseballEnd(int count) {
    return 'Après la manche $count, le plus de runs gagne.';
  }

  @override
  String rulesBaseballTie(int last) {
    return 'S’il y a égalité en tête, on joue une manche de plus sur le numéro suivant (10, puis 11…) jusqu’à ce que quelqu’un soit devant, au plus tard au $last.';
  }

  @override
  String rulesHitBeatLives(int lives) {
    return 'Il faut au moins 2 joueurs. Chacun commence avec $lives vies.';
  }

  @override
  String get rulesHitBeatFirst =>
      'Le premier joueur lance 3 fléchettes : son total devient la cible.';

  @override
  String get rulesHitBeatNext =>
      'Le suivant doit faire au moins autant. S’il y arrive, son total devient la nouvelle cible pour le joueur d’après.';

  @override
  String get rulesHitBeatFail =>
      'S’il fait moins, il perd une vie, et le joueur suivant fixe une nouvelle cible avec son propre total.';

  @override
  String get rulesHitBeatExample =>
      'Exemple : Ana fait 45, Bob doit faire 45 ou plus. Il fait 60 : Carla doit faire 60 ou plus.';

  @override
  String get rulesHitBeatEnd =>
      'Un joueur sans vie est éliminé. Le dernier joueur qui a encore des vies gagne.';

  @override
  String rulesPowersStart(int start) {
    return 'Chaque joueur part de $start et doit descendre exactement à 0.';
  }

  @override
  String get rulesPowersTotal =>
      'À son tour, il lance 3 fléchettes. Leur total n’est retiré que si c’est une puissance de deux : 1, 2, 4, 8, 16, 32, 64 ou 128.';

  @override
  String get rulesPowersExample => 'Exemple : 32 est retiré, 30 ne compte pas.';

  @override
  String get rulesPowersTooBig =>
      'Un total plus grand que ce qui reste ne compte pas non plus.';

  @override
  String get rulesPowersWin => 'Le premier à arriver exactement à 0 gagne.';

  @override
  String rulesBeerPour(int glass) {
    return 'Chaque fléchette verse son score en millilitres dans un verre de $glass ml : un triple 20 verse 60 ml, le plein centre 50 ml.';
  }

  @override
  String rulesBeerFull(int glass) {
    return 'Quand le verre atteint $glass ml, c’est une bière, et on commence un verre vide.';
  }

  @override
  String get rulesBeerSpill =>
      'Ce qui dépasse le bord est renversé : il ne passe pas dans le verre suivant. Exemple : à 480 ml, un triple 20 donne une bière et renverse 40 ml.';

  @override
  String rulesBeerRounds(int rounds) {
    return 'On joue $rounds manches de 3 fléchettes.';
  }

  @override
  String get rulesBeerEnd =>
      'Après la dernière manche, le plus de bières gagne. À égalité, le verre le plus plein l’emporte.';

  @override
  String rulesCombatSetup(int lives) {
    return 'Il faut au moins 2 joueurs. Chacun choisit un numéro de 1 à 20, différent des autres, et commence avec $lives vies.';
  }

  @override
  String get rulesCombatHit =>
      'Toucher le numéro d’un adversaire lui enlève des vies : 1 pour un simple, 2 pour un double, 3 pour un triple.';

  @override
  String rulesCombatHeal(int lives) {
    return 'Toucher son propre numéro redonne autant de vies, sans dépasser $lives. Un numéro que personne n’a choisi ne fait rien.';
  }

  @override
  String get rulesCombatExample =>
      'Exemple : Ana a le 20, Bob le 19. Ana touche un double 19 : Bob perd 2 vies. Bob touche un simple 19 : il en regagne 1.';

  @override
  String get rulesCombatEnd =>
      'Un joueur sans vie est éliminé et son numéro ne compte plus. Le dernier debout gagne, dès la fléchette qui élimine l’avant-dernier.';

  @override
  String get rulesRadarTargets =>
      'À chaque manche, le radar désigne trois cibles, les mêmes pour tous : un simple, un double et un triple, sur trois numéros différents.';

  @override
  String get rulesRadarDamage =>
      'Chaque fléchette dans une cible fait des dégâts : 1 pour le simple, 2 pour le double, 3 pour le triple. Ailleurs, rien. Exemple : si le radar montre 7, D12 et T3, un triple 3 fait 3 dégâts, un simple 12 aucun.';

  @override
  String get rulesRadarRepeat =>
      'Une même cible peut être touchée plusieurs fois dans la manche.';

  @override
  String rulesRadarRandom(int rounds) {
    return 'Les cibles changent à chaque manche, tirées au hasard au lancement de la partie. On joue $rounds manches de 3 fléchettes.';
  }

  @override
  String get rulesRadarEnd =>
      'Après la dernière manche, le plus de dégâts gagne. À égalité, le premier dans l’ordre de jeu l’emporte.';

  @override
  String rulesMinigolfCourse(int holes) {
    return 'Le parcours compte $holes trous. Chaque balle part du départ ; l’écran dit à quelle distance est le trou et quel numéro viser.';
  }

  @override
  String get rulesMinigolfDirection =>
      'Chaque fléchette est un coup. Le numéro touché donne la direction, comme une boussole : le 20 vers le haut, le 6 à droite, le 3 vers le bas, le 11 à gauche.';

  @override
  String get rulesMinigolfLength =>
      'L’anneau donne la longueur : triple 1 m, simple 2 m, double 3 m. Une balle qui s’arrête à 50 cm du trou ou moins tombe dedans.';

  @override
  String get rulesMinigolfExample =>
      'Exemple : le trou est 4 m plus haut. Un double 20 (3 m) puis un triple 20 (1 m) rentrent la balle ; un double 20 puis un simple 20 la font passer 1 m trop loin.';

  @override
  String get rulesMinigolfPutt =>
      'Le centre (25 ou 50) est un putt : il rentre la balle si elle est à 2 m du trou ou moins, sinon elle ne bouge pas. Une fléchette ratée compte un coup.';

  @override
  String get rulesMinigolfTurns =>
      'Chacun joue le trou à son tour, une volée à la fois, jusqu’à ce que tout le monde ait fini. Une volée arrêtée avant 3 fléchettes compte quand même 3 coups, sauf si la balle est rentrée.';

  @override
  String rulesMinigolfMax(int visits, int max) {
    return 'Après $visits volées sur un trou, une balle pas rentrée compte $max coups.';
  }

  @override
  String get rulesMinigolfEnd =>
      'Après le dernier trou, le moins de coups gagne. À égalité, le premier dans l’ordre de jeu l’emporte.';

  @override
  String rulesFootballPitch(int goal) {
    return 'Deux joueurs ou deux équipes. Le ballon part du centre du terrain, à $goal cases de chaque but.';
  }

  @override
  String get rulesFootballDirection =>
      'Le premier camp attaque vers le haut de la cible (le 20), le second vers le bas (le 3).';

  @override
  String get rulesFootballZones =>
      'Une fléchette dans la moitié haute (14, 9, 12, 5, 20, 1, 18, 4, 13) pousse le ballon vers le haut ; dans la moitié basse (10, 15, 2, 17, 3, 19, 7, 16, 8), vers le bas. Le 6 et le 11 ne le bougent pas.';

  @override
  String get rulesFootballPush =>
      'Un simple le pousse d’une case, un double de deux, un triple de trois. Le centre le pousse vers le but que vous attaquez : 1 case pour le 25, 2 pour le 50.';

  @override
  String get rulesFootballGoal =>
      'Un ballon qui atteint un but marque pour le camp qui attaque ce but, même poussé par l’adversaire (but contre son camp). Il revient alors au centre.';

  @override
  String get rulesFootballExample =>
      'Exemple : le premier camp fait triple 20 puis triple 5 : le ballon avance de 6 cases, c’est but.';

  @override
  String rulesFootballEnd(int rounds) {
    return 'Après $rounds manches, le plus de buts gagne. À égalité, on continue : le prochain but gagne.';
  }

  @override
  String get rulesWarlordStart =>
      'Il faut au moins 2 joueurs. Chacun choisit d’abord un numéro de départ, son premier territoire.';

  @override
  String get rulesWarlordNeighbours =>
      'Les voisins d’un numéro sont les deux numéros à côté sur la cible : le 20 est entre le 5 et le 1.';

  @override
  String get rulesWarlordClaim =>
      'N’importe quelle fléchette sur un numéro libre, voisin d’un de vos territoires, le prend.';

  @override
  String get rulesWarlordFortify =>
      'Un double sur un de vos territoires le fortifie.';

  @override
  String get rulesWarlordAttack =>
      'Un triple sur le territoire d’un adversaire, voisin d’un des vôtres, le prend. S’il est fortifié, un premier triple casse la fortification, un second le prend.';

  @override
  String get rulesWarlordNothing =>
      'Tout autre coup ne fait rien, le centre compris. Exemple : Ana tient le 20. Un simple 1 lui donne le 1, puis un simple 18 le 18. Un 6 ne fait rien : il n’est voisin d’aucun de ses territoires.';

  @override
  String get rulesWarlordOut => 'Un joueur sans territoire est éliminé.';

  @override
  String rulesWarlordEnd(int majority, int rounds) {
    return 'On gagne tout de suite avec $majority territoires, ou en restant seul. Sinon, après $rounds manches, le plus de territoires gagne, puis le plus de fortifications, puis le premier dans l’ordre de jeu.';
  }

  @override
  String rulesHorsesSetup(int pieces) {
    return 'De 2 à 4 joueurs, avec $pieces pions chacun, tous à l’écurie au départ.';
  }

  @override
  String rulesHorsesTrack(int track) {
    return 'La piste fait le tour de la cible en $track cases ; chaque joueur part d’un endroit différent.';
  }

  @override
  String get rulesHorsesDice =>
      'À chaque volée, l’écran lance deux dés. Une fléchette sur un numéro égal à un dé joue ce dé ; simple, double ou triple, c’est pareil. Chaque dé ne se joue qu’une fois.';

  @override
  String get rulesHorsesSix =>
      'Un 6 sort un pion de l’écurie s’il en reste. Sinon, le dé fait avancer votre pion le plus avancé d’autant de cases. Sans pion sur la piste, un autre dé ne fait rien.';

  @override
  String get rulesHorsesHome =>
      'Un pion qui dépasse la dernière case est rentré.';

  @override
  String get rulesHorsesCapture =>
      'Un pion qui s’arrête sur la case d’un pion adverse le renvoie à son écurie.';

  @override
  String get rulesHorsesExample =>
      'Exemple : les dés font 6 et 3. Un simple 6 sort un pion, puis un triple 3 le fait avancer de 3 cases. Un 5 ne fait rien.';

  @override
  String rulesHorsesEnd(int pieces) {
    return 'Le premier à rentrer ses $pieces pions gagne.';
  }

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyEmpty => 'Aucune session pour l’instant';

  @override
  String get historyLoadError => 'Impossible de charger l’historique.';

  @override
  String get historyClearAll => 'Tout effacer';

  @override
  String get historyTeamGames => 'Avec des parties en équipe';

  @override
  String historyGamesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '$count partie',
    );
    return '$_temp0';
  }

  @override
  String get historyDeleteTitle => 'Supprimer cette session ?';

  @override
  String historyDeleteBody(String when, String games) {
    return '$when · $games. Ses parties seront effacées pour de bon.';
  }

  @override
  String get historyClearTitle => 'Tout effacer ?';

  @override
  String historyClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count sessions',
      one: 'La session',
    );
    return '$_temp0 de l’historique et leurs statistiques seront effacées pour de bon. Les joueurs et la session en cours restent.';
  }

  @override
  String get historyDeleteFailed => 'Impossible de supprimer.';

  @override
  String get historyDatePattern => 'EEE dd/MM/yyyy · HH:mm';

  @override
  String get historyDetailDeleteTooltip => 'Supprimer la session';

  @override
  String get historyDetailDeleteBody =>
      'Ses parties seront effacées pour de bon.';

  @override
  String get historyDetailDeleteFailed =>
      'Impossible de supprimer cette session.';

  @override
  String get historySessionStats => 'Stats de la session';

  @override
  String historyGameTitle(int number, String config) {
    return 'Partie $number · $config';
  }

  @override
  String get historyTeamGame => 'En équipe';

  @override
  String historyWinner(String name) {
    return 'Vainqueur : $name';
  }

  @override
  String historyWinners(String name) {
    return 'Vainqueurs : $name';
  }

  @override
  String historyFriendSession(String name) {
    return 'Partie de $name';
  }

  @override
  String get historyFriendSessionUnknown => 'Partie d’un ami';

  @override
  String get historyDeletedAccount => 'Compte supprimé';

  @override
  String get historyHide => 'Masquer';

  @override
  String get historyHideConfirm => 'Session masquée.';

  @override
  String get historyHideFailed => 'Impossible de masquer cette session.';

  @override
  String historyHiddenSessions(int count) {
    return 'Sessions masquées ($count)';
  }

  @override
  String get historyShow => 'Afficher';

  @override
  String get historyUnfinished => 'Non terminée';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsChoosePlayers => 'Choisir les joueurs';

  @override
  String get statsLoadError => 'Impossible de charger les statistiques.';

  @override
  String get statsEmpty => 'Aucune partie jouée pour l’instant';

  @override
  String get statsPeriodAll => 'Global';

  @override
  String get statsPeriodDay => '24 h';

  @override
  String get statsPeriodWeek => '7 j';

  @override
  String get statsPeriodMonth => '30 j';

  @override
  String get statsParticipationAll => 'Toutes';

  @override
  String get statsParticipationSolo => 'Solo';

  @override
  String get statsParticipationTeam => 'En équipe';

  @override
  String get statsStartScoreAll => 'Tous';

  @override
  String get statsNoGames => 'Aucune partie pour ce choix';

  @override
  String get statsPlayersTitle => 'Joueurs affichés';

  @override
  String get statsUncheckAll => 'Tout décocher';

  @override
  String get statsCheckAll => 'Tout cocher';

  @override
  String get statsConfirm => 'Valider';

  @override
  String statsPercent(int value) {
    return '$value %';
  }

  @override
  String get statsGamesPlayed => 'Parties terminées';

  @override
  String get statsWins => 'Victoires';

  @override
  String get statsAverage => 'Moyenne';

  @override
  String get statsFirstNine => 'Moyenne des 9 premières';

  @override
  String get statsBestVisit => 'Meilleure volée';

  @override
  String get statsCheckout => 'Checkout';

  @override
  String get statsBestCheckout => 'Meilleure finition';

  @override
  String get statsShortestLeg => 'Manche la plus courte';

  @override
  String statsDartsValue(int count) {
    return '$count fl.';
  }

  @override
  String get statsDartsPerLeg => 'Fléchettes par manche gagnée';

  @override
  String get statsDartsThrown => 'Fléchettes lancées';

  @override
  String get statsMatchesPlayed => 'Matchs joués';

  @override
  String get statsMatchesWon => 'Matchs gagnés';

  @override
  String get statsBestRound => 'Meilleur round';

  @override
  String statsMarksValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marques',
      one: '$count marque',
    );
    return '$_temp0';
  }

  @override
  String get statsFiveMarks => '5 marques et +';

  @override
  String get statsSevenMarks => '7 marques et +';

  @override
  String get statsNineMarks => '9 marques';

  @override
  String get statsRoundsPerGame => 'Rounds par partie';

  @override
  String get statsShortestGame => 'Partie la plus courte';

  @override
  String get statsPointsPerGame => 'Points par partie';

  @override
  String get statsBulls => 'Bulls';

  @override
  String get statsRoundsPlayed => 'Rounds joués';

  @override
  String get statsAverageScore => 'Score moyen';

  @override
  String get statsBestScore => 'Meilleur score';

  @override
  String get shareUnreachable => 'Connexion impossible. Vérifiez le réseau.';

  @override
  String get shareIncompatible =>
      'Un des téléphones utilise une autre version de l’application : mettez-la à jour sur les deux.';

  @override
  String get shareTitle => 'Session partagée';

  @override
  String get shareHintLocked =>
      'Sur l’autre téléphone : « Rejoindre une session » à l’accueil, puis ce code. Il affiche la partie.';

  @override
  String get shareHintOpen =>
      'Sur l’autre téléphone : « Rejoindre une session » à l’accueil, puis ce code. Il affiche la partie, et peut saisir lui aussi.';

  @override
  String get shareLost =>
      'Connexion perdue : elle reprend dès que le réseau revient.';

  @override
  String get shareLockInput => 'Saisie sur ce téléphone seulement';

  @override
  String get shareLockInputNote => 'Les autres téléphones ne font qu’afficher.';

  @override
  String shareJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appareils ont rejoint',
      one: '1 appareil a rejoint',
    );
    return '$_temp0';
  }

  @override
  String get shareRetry => 'Réessayer';

  @override
  String get shareStop => 'Arrêter le partage';

  @override
  String get shareClose => 'Fermer';

  @override
  String get shareJoinTitle => 'Rejoindre une session';

  @override
  String get shareJoinHint =>
      'Le code s’affiche sur le téléphone qui partage la session : l’icône de partage, en haut de la partie.';

  @override
  String get shareCodeLabel => 'Code';

  @override
  String get shareNotFound => 'Aucune session partagée sous ce code.';

  @override
  String get shareJoinButton => 'Rejoindre';

  @override
  String get shareKeepTitle => 'Garder cette session ?';

  @override
  String get shareKeepBody =>
      'Elle s’ajoute à l’historique et aux statistiques de ce téléphone. Qui est qui ?';

  @override
  String get shareKeepNewPlayer => 'Nouveau joueur';

  @override
  String get shareKeepClash =>
      'Deux personnes ne peuvent pas être le même joueur.';

  @override
  String get shareKeepEndsOpen =>
      'La session en cours sur ce téléphone sera terminée : elle passe dans l’historique.';

  @override
  String get shareKeepNo => 'Ne pas garder';

  @override
  String get shareKeepYes => 'Garder';

  @override
  String get avatarTitle => 'Avatar';

  @override
  String get avatarIconHeading => 'Icône';

  @override
  String get avatarColorHeading => 'Couleur';

  @override
  String get avatarOk => 'OK';

  @override
  String get avatarClose => 'Fermer';

  @override
  String get avatarMenuItem => 'Avatar…';

  @override
  String get avatarChange => 'Changer l’avatar';

  @override
  String get avatarIconDart => 'Fléchette';

  @override
  String get avatarIconTarget => 'Cible';

  @override
  String get avatarIconBullseye => 'Mouche';

  @override
  String get avatarIconCrosshair => 'Viseur';

  @override
  String get avatarIconTrophy => 'Trophée';

  @override
  String get avatarIconMedal => 'Médaille';

  @override
  String get avatarIconFlame => 'Flamme';

  @override
  String get avatarIconBolt => 'Éclair';

  @override
  String get avatarIconStar => 'Étoile';

  @override
  String get avatarIconDiamond => 'Diamant';

  @override
  String get avatarIconBeer => 'Bière';

  @override
  String get avatarIconRocket => 'Fusée';

  @override
  String get avatarColorRed => 'Rouge';

  @override
  String get avatarColorPink => 'Rose';

  @override
  String get avatarColorPurple => 'Violet';

  @override
  String get avatarColorIndigo => 'Indigo';

  @override
  String get avatarColorBlue => 'Bleu';

  @override
  String get avatarColorTeal => 'Sarcelle';

  @override
  String get avatarColorGreen => 'Vert';

  @override
  String get avatarColorOrange => 'Orange';

  @override
  String get avatarColorBrown => 'Marron';

  @override
  String get avatarColorSlate => 'Ardoise';

  @override
  String get accountMyTitle => 'Mon compte';

  @override
  String get accountMenuTooltip => 'Compte';

  @override
  String homeGreeting(String name) {
    return 'Bonjour $name';
  }

  @override
  String get accountSignUpNotice =>
      'Ouvrez le lien de l’email de confirmation, puis connectez-vous ici. Si un compte existe déjà avec cet email, vous ne recevrez rien : essayez de réinitialiser le mot de passe.';

  @override
  String get settingsPlayers => 'Joueurs';

  @override
  String playersRemove(int count) {
    return 'Retirer ($count)';
  }

  @override
  String playersRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer ces $count joueurs ?',
      one: 'Retirer ce joueur ?',
    );
    return '$_temp0';
  }

  @override
  String get playersRemoveBody =>
      'Un joueur qui n’a jamais joué est supprimé. Un joueur qui a déjà joué est archivé : ses parties restent dans l’historique et les stats, et vous pouvez le restaurer.';

  @override
  String playersArchivedTitle(int count) {
    return 'Archivés ($count)';
  }

  @override
  String get playersRestore => 'Restaurer';

  @override
  String get playersOwnHint => 'C’est vous : ne peut pas être retiré.';

  @override
  String get playersFriendHint => 'Ami : à retirer depuis vos amis.';

  @override
  String get playersEmpty => 'Aucun joueur.';

  @override
  String get accountSyncRetry => 'Réessayer';

  @override
  String get friendsTitle => 'Amis';

  @override
  String friendsYourCode(String code) {
    return 'Votre code : $code';
  }

  @override
  String get friendsCopyCode => 'Copier le code';

  @override
  String get friendsCodeCopied => 'Code copié';

  @override
  String get friendsShowQr => 'QR code';

  @override
  String get friendsQrTitle => 'Votre code d’ami';

  @override
  String get friendsQrHint =>
      'Scannez-le avec l’appareil photo : le lien ouvre l’application web. Dans l’application, saisissez le code.';

  @override
  String get friendsCopyLink => 'Copier le lien';

  @override
  String get friendsLinkCopied => 'Lien copié';

  @override
  String get friendsAdd => 'Ajouter un ami';

  @override
  String get friendsCodeLabel => 'Code d’ami';

  @override
  String get friendsSend => 'Envoyer la demande';

  @override
  String friendsRequestsHeading(int count) {
    return 'Demandes ($count)';
  }

  @override
  String get friendsRefuse => 'Refuser';

  @override
  String get friendsAccept => 'Accepter';

  @override
  String get friendsListHeading => 'Vos amis';

  @override
  String get friendsEmpty => 'Partagez votre code pour jouer avec vos amis';

  @override
  String get friendsChangeCode => 'Changer de code';

  @override
  String get friendsChangeCodeBody => 'L’ancien code ne marchera plus.';

  @override
  String get friendsChangeCodeConfirm => 'Changer';

  @override
  String get friendsRequestSent => 'Demande envoyée';

  @override
  String get friendsNowFriends => 'Vous êtes maintenant amis.';

  @override
  String get friendsCodeUnknown => 'Code inconnu';

  @override
  String get friendsAlreadyFriends => 'Vous êtes déjà amis.';

  @override
  String get friendsOwnCode => 'C’est votre propre code.';

  @override
  String get friendsRateLimited => 'Trop d’essais. Réessayez dans une heure.';

  @override
  String get friendsNoOwnPlayer =>
      'Votre profil n’est pas encore prêt. Synchronisez, puis réessayez.';

  @override
  String get friendsRemove => 'Retirer';

  @override
  String friendsRemoveTitle(String name) {
    return 'Retirer $name de vos amis ?';
  }

  @override
  String friendsRemoveBody(String name) {
    return 'Les sessions déjà partagées restent visibles des deux côtés. Les prochaines ne seront plus partagées. $name reste dans vos joueurs.';
  }

  @override
  String get friendsRemoveFailed => 'Impossible de retirer cet ami.';

  @override
  String get friendsConnectionFailed =>
      'Connexion impossible. Vérifiez le réseau, puis réessayez.';

  @override
  String get friendsSyncFailed =>
      'La synchronisation a échoué ; elle sera retentée.';

  @override
  String get friendsClaimRefused =>
      'Votre joueur n’a pas pu être lié à votre compte. Déconnectez-vous puis reconnectez-vous pour réessayer.';

  @override
  String friendsMoreActions(String name) {
    return 'Plus d’actions pour $name';
  }

  @override
  String get historyMenuTooltip => 'Plus d’actions sur l’historique';

  @override
  String get playersActionFailed => 'Action impossible. Réessayez.';

  @override
  String get playersLink => 'Lier à un ami';

  @override
  String playersLinkTitle(String name) {
    return '$name est lequel de vos amis ?';
  }

  @override
  String get playersLinkBody =>
      'Ses anciennes parties s’affichent sous l’ami, sur vos appareils. Seules les prochaines parties seront partagées avec lui.';
}
