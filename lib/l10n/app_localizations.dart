import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Name of the app, shown by the system (task switcher).
  ///
  /// In fr, this message translates to:
  /// **'Darts'**
  String get appTitle;

  /// Settings: title of the language choice.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguageTitle;

  /// Settings: language choice that follows the phone's language.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsLanguageSystem;

  /// Settings: language choice, French. Written in its own language in every locale.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageFrench;

  /// Settings: language choice, English. Written in its own language in every locale.
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Dialogs: dismiss without doing anything.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// Dialogs and menus: delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// Dialogs and menus: rename.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get commonRename;

  /// Home: tooltip of the settings button.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get homeSettingsTooltip;

  /// Home: button starting a new session.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle session'**
  String get homeNewSession;

  /// Home: button resuming the open session.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre la session'**
  String get homeResume;

  /// Home: shown when no session is open.
  ///
  /// In fr, this message translates to:
  /// **'Aucune session à reprendre'**
  String get homeNothingToResume;

  /// Home: error when the open session cannot be looked up.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier une session en cours.'**
  String get homeResumeCheckFailed;

  /// Home: button opening the history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get homeHistory;

  /// Home: button opening the statistics.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get homeStats;

  /// Home: button joining a session shared by another device.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre une session'**
  String get homeJoin;

  /// Home: title of the dialog asking to end the open session.
  ///
  /// In fr, this message translates to:
  /// **'Une session est en cours'**
  String get homeAbandonTitle;

  /// Home: body of the dialog asking to end the open session.
  ///
  /// In fr, this message translates to:
  /// **'La terminer pour en commencer une nouvelle ? Elle passera dans l’historique au lancement de la nouvelle partie.'**
  String get homeAbandonBody;

  /// Home: confirm button ending the open session.
  ///
  /// In fr, this message translates to:
  /// **'Terminer et commencer'**
  String get homeAbandonConfirm;

  /// Home: snackbar when the next game fails to start.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de lancer la partie. Réessayez.'**
  String get homeStartGameFailed;

  /// Home: snackbar when keeping a joined session fails.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de garder la session.'**
  String get homeKeepFailed;

  /// Setup: title when starting a session.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle session'**
  String get setupTitleNewSession;

  /// Setup: title for the next game of a session.
  ///
  /// In fr, this message translates to:
  /// **'Partie suivante'**
  String get setupTitleNextGame;

  /// Setup: title when a game is cancelled and restarted.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle partie'**
  String get setupTitleNewGame;

  /// Setup: heading of the player list.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs'**
  String get setupPlayersTitle;

  /// Setup: error when the player catalog cannot be read.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les joueurs.'**
  String get setupLoadFailed;

  /// Setup: shown when the catalog is empty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur — ajoutez-en un ci-dessous'**
  String get setupNoPlayers;

  /// Setup: the signed-in person's own player in the list.
  ///
  /// In fr, this message translates to:
  /// **'{name} (vous)'**
  String setupPlayerYou(String name);

  /// Setup: tooltip of a player's menu.
  ///
  /// In fr, this message translates to:
  /// **'Options de {name}'**
  String setupPlayerOptions(String name);

  /// Setup: label of the new player name field.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un joueur'**
  String get setupAddPlayerLabel;

  /// Setup: tooltip of the add player button.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get setupAddTooltip;

  /// Setup: tooltip removing a virtual opponent.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name}'**
  String setupRemoveBot(String name);

  /// Setup: chip adding a virtual opponent.
  ///
  /// In fr, this message translates to:
  /// **'Adversaire virtuel'**
  String get setupVirtualOpponent;

  /// Setup: heading of the throwing order.
  ///
  /// In fr, this message translates to:
  /// **'Ordre de jeu'**
  String get setupOrderTitle;

  /// Setup: how to reorder the players.
  ///
  /// In fr, this message translates to:
  /// **'Faites glisser la poignée, ou maintenez une ligne appuyée, pour changer l’ordre'**
  String get setupOrderHint;

  /// Setup: tooltip of a player's drag handle.
  ///
  /// In fr, this message translates to:
  /// **'Déplacer {name}'**
  String setupMovePlayer(String name);

  /// Setup: heading of the teams choice.
  ///
  /// In fr, this message translates to:
  /// **'Équipes'**
  String get setupTeamsTitle;

  /// Setup: no teams.
  ///
  /// In fr, this message translates to:
  /// **'Sans'**
  String get setupTeamsNone;

  /// Setup: number of teams to play in.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} équipe} other{{count} équipes}}'**
  String setupTeamCount(int count);

  /// Setup: tooltip naming a team by its number.
  ///
  /// In fr, this message translates to:
  /// **'Équipe {number}'**
  String setupTeamName(int number);

  /// Setup: one line of the teams summary.
  ///
  /// In fr, this message translates to:
  /// **'Équipe {number} : {name}'**
  String setupTeamSummary(int number, String name);

  /// Setup: heading of the game and rules choice.
  ///
  /// In fr, this message translates to:
  /// **'Partie'**
  String get setupGameTitle;

  /// Setup: chip picking a random game.
  ///
  /// In fr, this message translates to:
  /// **'Aléatoire'**
  String get setupRandom;

  /// Setup: tooltip of the random game chip.
  ///
  /// In fr, this message translates to:
  /// **'Une partie et des règles au hasard, jouables par les joueurs choisis'**
  String get setupRandomTooltip;

  /// Setup: button typing an X01 start score.
  ///
  /// In fr, this message translates to:
  /// **'Autre score…'**
  String get setupCustomScore;

  /// Setup: button showing a typed X01 start score.
  ///
  /// In fr, this message translates to:
  /// **'Score de départ : {score}'**
  String setupStartScoreValue(int score);

  /// Setup: X01 double-in switch.
  ///
  /// In fr, this message translates to:
  /// **'Double-in'**
  String get setupDoubleIn;

  /// Setup: explains double-in.
  ///
  /// In fr, this message translates to:
  /// **'Rien ne compte avant le premier double'**
  String get setupDoubleInHint;

  /// Setup: X01 checkout percentage switch.
  ///
  /// In fr, this message translates to:
  /// **'Pourcentage de checkout'**
  String get setupCheckoutRate;

  /// Setup: explains the checkout percentage.
  ///
  /// In fr, this message translates to:
  /// **'Demande les fléchettes tirées sur un double'**
  String get setupCheckoutRateHint;

  /// Setup: X01 played in a single leg.
  ///
  /// In fr, this message translates to:
  /// **'1 manche'**
  String get setupLegsOne;

  /// Setup: X01 won by the first to win some legs.
  ///
  /// In fr, this message translates to:
  /// **'1er à {legs}'**
  String setupLegsFirstTo(int legs);

  /// Setup: X01 not played in sets.
  ///
  /// In fr, this message translates to:
  /// **'Sans sets'**
  String get setupNoSets;

  /// Setup: X01 sets to win.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} set} other{{count} sets}}'**
  String setupSets(int count);

  /// Setup: Cricket variant.
  ///
  /// In fr, this message translates to:
  /// **'Standard'**
  String get setupCricketStandard;

  /// Setup: Cricket variant.
  ///
  /// In fr, this message translates to:
  /// **'Cut-Throat'**
  String get setupCricketCutThroat;

  /// Setup: Cricket input on the board.
  ///
  /// In fr, this message translates to:
  /// **'Saisie sur le tableau'**
  String get setupCricketBoard;

  /// Setup: Cricket input on a keypad.
  ///
  /// In fr, this message translates to:
  /// **'Clavier fléchettes'**
  String get setupCricketKeypad;

  /// Setup: Shanghai instant win switch.
  ///
  /// In fr, this message translates to:
  /// **'Shanghai instantané'**
  String get setupShanghaiInstant;

  /// Setup: lives at the start of a game.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} vie} other{{count} vies}}'**
  String setupLives(int count);

  /// Setup: Killer doubles needed to become a killer.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} double} other{{count} doubles}}'**
  String setupDoubles(int count);

  /// Setup: number of holes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} trou} other{{count} trous}}'**
  String setupHoles(int count);

  /// Setup: Around the Clock ends on the bull.
  ///
  /// In fr, this message translates to:
  /// **'Finir par le bull'**
  String get setupFinishOnBull;

  /// Setup: number of rounds.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} manche} other{{count} manches}}'**
  String setupRounds(int count);

  /// Setup: number of pieces per player.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} pion} other{{count} pions}}'**
  String setupPieces(int count);

  /// Setup: why the game cannot start, a team is empty.
  ///
  /// In fr, this message translates to:
  /// **'Chaque équipe doit avoir au moins un joueur'**
  String get setupProblemEmptyTeam;

  /// Setup: why the game cannot start, a virtual opponent cannot play it.
  ///
  /// In fr, this message translates to:
  /// **'L’adversaire virtuel ne joue qu’aux jeux saisis au total : X01, Count-Up, Hit and Beat, Puissances de deux'**
  String get setupProblemBotCannotPlay;

  /// Setup: the game needs more players.
  ///
  /// In fr, this message translates to:
  /// **'{game} : au moins {count} joueurs'**
  String setupProblemTooFewPlayers(String game, int count);

  /// Setup: the game needs more teams.
  ///
  /// In fr, this message translates to:
  /// **'{game} : au moins {count} équipes'**
  String setupProblemTooFewTeams(String game, int count);

  /// Setup: the game takes fewer players.
  ///
  /// In fr, this message translates to:
  /// **'{game} : {count} joueurs au plus'**
  String setupProblemTooManyPlayers(String game, int count);

  /// Setup: the game takes fewer teams.
  ///
  /// In fr, this message translates to:
  /// **'{game} : {count} équipes au plus'**
  String setupProblemTooManyTeams(String game, int count);

  /// Setup: the session refused the setup.
  ///
  /// In fr, this message translates to:
  /// **'Ces règles ne peuvent pas être jouées'**
  String get setupProblemRefused;

  /// Setup: a player name is empty.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est vide'**
  String get setupNameEmpty;

  /// Setup: a player name is already used.
  ///
  /// In fr, this message translates to:
  /// **'Ce nom est déjà pris'**
  String get setupNameTaken;

  /// Setup: title of the dialog deleting a player.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer {name} ?'**
  String setupRemoveTitle(String name);

  /// Setup: body of the dialog deleting a player.
  ///
  /// In fr, this message translates to:
  /// **'S’il a déjà joué, il est archivé : ses parties restent lisibles.'**
  String get setupRemoveBody;

  /// Setup: title of the virtual opponent level dialog.
  ///
  /// In fr, this message translates to:
  /// **'Niveau de l’adversaire'**
  String get setupBotLevelTitle;

  /// Setup: a virtual opponent level, as a three-dart average.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne {average}'**
  String setupBotAverage(int average);

  /// Setup: title of the X01 start score dialog.
  ///
  /// In fr, this message translates to:
  /// **'Score de départ'**
  String get setupStartScoreTitle;

  /// Setup: hint of the X01 start score field.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple 1001'**
  String get setupStartScoreHint;

  /// Setup: confirms the typed start score.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get setupStartScoreConfirm;

  /// Setup: button showing the rules.
  ///
  /// In fr, this message translates to:
  /// **'Règles'**
  String get setupRulesButton;

  /// Setup: title of the rules dialog.
  ///
  /// In fr, this message translates to:
  /// **'Règles · {game}'**
  String setupRulesTitle(String game);

  /// Setup: closes the rules dialog.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get setupRulesGotIt;

  /// Setup: button starting the game.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la partie'**
  String get setupStart;

  /// Settings: screen title.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// Settings: heading of the account section.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsAccountTitle;

  /// Settings: account row when signed out.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get settingsAccountSignIn;

  /// Settings: account row hint when signed out.
  ///
  /// In fr, this message translates to:
  /// **'Historique et statistiques sur tous vos appareils'**
  String get settingsAccountSignedOutHint;

  /// Settings: account row hint when signed in.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation, déconnexion'**
  String get settingsAccountSignedInHint;

  /// Settings: heading of the game screen section.
  ///
  /// In fr, this message translates to:
  /// **'Écran de jeu'**
  String get settingsGameScreenTitle;

  /// Settings: portrait lock switch.
  ///
  /// In fr, this message translates to:
  /// **'Verrouiller en portrait'**
  String get settingsPortraitLock;

  /// Settings: explains the portrait lock.
  ///
  /// In fr, this message translates to:
  /// **'L’écran de jeu ne passe plus en paysage quand le téléphone tourne'**
  String get settingsPortraitLockHint;

  /// Settings: heading of the app version.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsVersionTitle;

  /// Settings: heading of the privacy policy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get settingsPrivacyTitle;

  /// Settings: error when the privacy text cannot be read.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger la politique de confidentialité.'**
  String get settingsPrivacyLoadFailed;

  /// Welcome: line under the app name.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver votre historique et vos statistiques sur tous vos appareils.'**
  String get welcomeIntro;

  /// Welcome: button playing without an account.
  ///
  /// In fr, this message translates to:
  /// **'Jouer hors ligne'**
  String get welcomePlayOffline;

  /// Welcome: what playing offline means.
  ///
  /// In fr, this message translates to:
  /// **'Tout reste sur cet appareil. Vous pourrez créer un compte plus tard, dans les réglages.'**
  String get welcomeOfflineNote;

  /// Account: screen title.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountTitle;

  /// Account: what an account does.
  ///
  /// In fr, this message translates to:
  /// **'Avec un compte, votre historique et vos statistiques vous suivent sur tous vos appareils. Sans compte, tout reste sur cet appareil.'**
  String get accountIntro;

  /// Account: sign in tab and button.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get accountModeSignIn;

  /// Account: sign up tab.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get accountModeSignUp;

  /// Account: sign up button.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get accountSubmitSignUp;

  /// Account: label of the email field.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get accountEmailLabel;

  /// Account: email field error.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une adresse email.'**
  String get accountEmailInvalid;

  /// Account: label of the password field.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get accountPasswordLabel;

  /// Account: helper under a new password field.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères'**
  String get accountPasswordHelper;

  /// Account: tooltip showing the password.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get accountPasswordShow;

  /// Account: tooltip hiding the password.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get accountPasswordHide;

  /// Account: password field error when empty.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un mot de passe.'**
  String get accountPasswordEmpty;

  /// Account: password field error when too short.
  ///
  /// In fr, this message translates to:
  /// **'Au moins 8 caractères.'**
  String get accountPasswordTooShort;

  /// Account: button opening the password reset dialog.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get accountForgotPassword;

  /// Account: between the form and the Google button.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get accountOr;

  /// Account: Google sign in button.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get accountGoogle;

  /// Account: notice after creating an account.
  ///
  /// In fr, this message translates to:
  /// **'Un email de confirmation a été envoyé à {email}. Ouvrez le lien, puis connectez-vous ici.'**
  String accountConfirmationSent(String email);

  /// Account: notice after asking for a password reset.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour {email}, un lien pour choisir un nouveau mot de passe vient de lui être envoyé.'**
  String accountResetSent(String email);

  /// Account: title of the password reset dialog.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get accountResetTitle;

  /// Account: helper of the password reset field.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevrez un lien pour en choisir un nouveau.'**
  String get accountResetHelper;

  /// Account: sends the password reset link.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get accountResetSend;

  /// Account: sign in failed on the credentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get accountProblemWrongCredentials;

  /// Account: the address is not confirmed yet.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez d’abord votre adresse : ouvrez le lien reçu par email.'**
  String get accountProblemEmailNotConfirmed;

  /// Account: sign up with a known address.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà pour cette adresse. Connectez-vous.'**
  String get accountProblemEmailTaken;

  /// Account: the server refused the password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible : au moins 8 caractères.'**
  String get accountProblemWeakPassword;

  /// Account: the server refused the address.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide.'**
  String get accountProblemInvalidEmail;

  /// Account: rate limit reached.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Réessayez dans quelques minutes.'**
  String get accountProblemTooManyEmails;

  /// Account: the server cannot be reached.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez le réseau.'**
  String get accountProblemNetwork;

  /// Account: the server lacks the accounts' tables.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur des comptes n’est pas encore installé. Réessayez plus tard.'**
  String get accountProblemServerNotReady;

  /// Account: any other failure.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get accountProblemUnknown;

  /// Account: heading above the signed in email.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get accountSignedInTitle;

  /// Account: heading of the own player.
  ///
  /// In fr, this message translates to:
  /// **'Votre joueur'**
  String get accountOwnPlayerTitle;

  /// Account: own player not here yet.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchronisation…'**
  String get accountOwnPlayerWaiting;

  /// Account: what the own player is.
  ///
  /// In fr, this message translates to:
  /// **'Toujours dans la liste des joueurs, coché pour une nouvelle session.'**
  String get accountOwnPlayerHint;

  /// Account: heading of the sync status.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation'**
  String get accountSyncTitle;

  /// Account: a sync is running.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get accountSyncing;

  /// Account: sync failed because the server lacks the accounts' tables.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur des comptes n’est pas encore installé : rien n’a pu être synchronisé. Vos parties restent sur cet appareil.'**
  String get accountSyncServerNotReady;

  /// Account: sync failed.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchronisation échouée. Vos parties restent sur cet appareil et partiront à la prochaine.'**
  String get accountSyncFailed;

  /// Account: time of the last good sync, as HH:MM.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé à {time}'**
  String accountSyncedAt(String time);

  /// Account: nothing synced in this run yet.
  ///
  /// In fr, this message translates to:
  /// **'Historique et statistiques synchronisés avec votre compte.'**
  String get accountSyncedAll;

  /// Account: button syncing now.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser maintenant'**
  String get accountSyncNow;

  /// Account: sign out button.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get accountSignOut;

  /// Account: what signing out does.
  ///
  /// In fr, this message translates to:
  /// **'Les parties jouées connecté restent dans votre compte et quittent cet appareil. Celles jouées sans compte restent ici.'**
  String get accountSignOutNote;

  /// Account: delete account button.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get accountDelete;

  /// Account: title of the dialog when signing out would lose games.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation impossible'**
  String get accountSignOutBlockedTitle;

  /// Account: body of the dialog when signing out would lose games.
  ///
  /// In fr, this message translates to:
  /// **'Les dernières parties de cet appareil ne sont pas encore dans votre compte. En vous déconnectant maintenant, elles seront perdues.'**
  String get accountSignOutBlockedBody;

  /// Account: keeps the session open.
  ///
  /// In fr, this message translates to:
  /// **'Rester connecté'**
  String get accountStaySignedIn;

  /// Account: signs out losing games.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter quand même'**
  String get accountSignOutAnyway;

  /// Account: title of the delete account dialog.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le compte ?'**
  String get accountDeleteTitle;

  /// Account: body of the delete account dialog.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte, et l’historique et les statistiques qu’il garde, seront effacés définitivement de nos serveurs. Cet appareil garde sa copie.'**
  String get accountDeleteBody;

  /// Account: title of the new password dialog.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get accountNewPasswordTitle;

  /// Account: closes the new password dialog.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get accountNewPasswordLater;

  /// Account: saves the new password.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get accountNewPasswordSave;

  /// Account: title of the own player rename dialog.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get accountOwnNameTitle;

  /// Account: own player name is empty.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un nom.'**
  String get accountOwnNameEmpty;

  /// Account: own player name is used by another player.
  ///
  /// In fr, this message translates to:
  /// **'Un autre joueur porte déjà ce nom.'**
  String get accountOwnNameTaken;

  /// Account: name of the own player when the account gives none.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get accountFallbackName;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
