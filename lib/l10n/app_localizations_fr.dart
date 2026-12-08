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
}
