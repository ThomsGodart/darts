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

  /// Dialogs: affirmative answer.
  ///
  /// In fr, this message translates to:
  /// **'Oui'**
  String get commonYes;

  /// Game name: X01 (501, 301…).
  ///
  /// In fr, this message translates to:
  /// **'X01'**
  String get kindX01;

  /// Game name: Cricket.
  ///
  /// In fr, this message translates to:
  /// **'Cricket'**
  String get kindCricket;

  /// Game name: Shanghai.
  ///
  /// In fr, this message translates to:
  /// **'Shanghai'**
  String get kindShanghai;

  /// Game name: Killer.
  ///
  /// In fr, this message translates to:
  /// **'Killer'**
  String get kindKiller;

  /// Game name: Halve-It.
  ///
  /// In fr, this message translates to:
  /// **'Halve-It'**
  String get kindHalveIt;

  /// Game name: Golf.
  ///
  /// In fr, this message translates to:
  /// **'Golf'**
  String get kindGolf;

  /// Game name: Around the Clock.
  ///
  /// In fr, this message translates to:
  /// **'Tour de l’horloge'**
  String get kindAroundTheClock;

  /// Game name: Bob’s 27.
  ///
  /// In fr, this message translates to:
  /// **'Bob’s 27'**
  String get kindBobs27;

  /// Game name: Count-Up.
  ///
  /// In fr, this message translates to:
  /// **'Count-Up'**
  String get kindCountUp;

  /// Game name: Baseball.
  ///
  /// In fr, this message translates to:
  /// **'Baseball'**
  String get kindBaseball;

  /// Game name: Hit and Beat.
  ///
  /// In fr, this message translates to:
  /// **'Hit and Beat'**
  String get kindHitAndBeat;

  /// Game name: Powers of Two.
  ///
  /// In fr, this message translates to:
  /// **'Puissances de deux'**
  String get kindPowersOfTwo;

  /// Game name: Beer Tap.
  ///
  /// In fr, this message translates to:
  /// **'Tireuse à bière'**
  String get kindBeerTap;

  /// Game name: Combat.
  ///
  /// In fr, this message translates to:
  /// **'Combat'**
  String get kindCombat;

  /// Game name: Radar.
  ///
  /// In fr, this message translates to:
  /// **'Radar'**
  String get kindRadar;

  /// Game name: Minigolf.
  ///
  /// In fr, this message translates to:
  /// **'Minigolf'**
  String get kindMinigolf;

  /// Game name: Football.
  ///
  /// In fr, this message translates to:
  /// **'Football'**
  String get kindFootball;

  /// Game name: Warlord.
  ///
  /// In fr, this message translates to:
  /// **'Warlord'**
  String get kindWarlord;

  /// Game name: the horse race board game (Ludo).
  ///
  /// In fr, this message translates to:
  /// **'Petits chevaux'**
  String get kindHorses;

  /// Rules label of an X01 game: start score and out rule.
  ///
  /// In fr, this message translates to:
  /// **'{score} {outRule}'**
  String configX01(int score, String outRule);

  /// Rules label of an X01 game with a double to start.
  ///
  /// In fr, this message translates to:
  /// **'{score} Double-in {outRule}'**
  String configX01DoubleIn(int score, String outRule);

  /// X01 out rule: any dart finishes.
  ///
  /// In fr, this message translates to:
  /// **'Straight-out'**
  String get configOutStraight;

  /// X01 out rule: a double finishes.
  ///
  /// In fr, this message translates to:
  /// **'Double-out'**
  String get configOutDouble;

  /// X01 out rule: a double or a treble finishes.
  ///
  /// In fr, this message translates to:
  /// **'Master-out'**
  String get configOutMaster;

  /// Cricket variant: points go to the opponents.
  ///
  /// In fr, this message translates to:
  /// **'Cut-Throat'**
  String get configCutThroat;

  /// Rules label of a Shanghai game without the instant win.
  ///
  /// In fr, this message translates to:
  /// **'sans instant'**
  String get configNoInstant;

  /// Short number of lives in a rules label.
  ///
  /// In fr, this message translates to:
  /// **'{count}v'**
  String configLives(int count);

  /// Killer: doubles needed to become a killer, in a rules label.
  ///
  /// In fr, this message translates to:
  /// **'{count}D'**
  String configKillerDoubles(int count);

  /// Rules label of an Around the Clock game that ends on the bull.
  ///
  /// In fr, this message translates to:
  /// **'bull'**
  String get configBull;

  /// Heading of the match score when played in sets.
  ///
  /// In fr, this message translates to:
  /// **'Sets (manches)'**
  String get configMatchSetsHeading;

  /// Heading of the match score when played in legs only.
  ///
  /// In fr, this message translates to:
  /// **'Manches'**
  String get configMatchLegsHeading;

  /// A heading then a match score.
  ///
  /// In fr, this message translates to:
  /// **'{heading} : {score}'**
  String gameMatchScore(String heading, String score);

  /// Sets won by a player in a match.
  ///
  /// In fr, this message translates to:
  /// **'Sets'**
  String get gameSets;

  /// Legs won by a player in a match.
  ///
  /// In fr, this message translates to:
  /// **'Manches'**
  String get gameLegs;

  /// Stats column: three-dart average.
  ///
  /// In fr, this message translates to:
  /// **'moy.'**
  String get gameStatAverage;

  /// Stats column: best visit.
  ///
  /// In fr, this message translates to:
  /// **'max'**
  String get gameStatMax;

  /// Stats column: points.
  ///
  /// In fr, this message translates to:
  /// **'pts'**
  String get gameStatPoints;

  /// Stats column: marks per round (Cricket).
  ///
  /// In fr, this message translates to:
  /// **'MPR'**
  String get gameStatMpr;

  /// Stats column: the number a player chose.
  ///
  /// In fr, this message translates to:
  /// **'n°'**
  String get gameStatNumber;

  /// Stats column: lives left.
  ///
  /// In fr, this message translates to:
  /// **'vies'**
  String get gameStatLives;

  /// Stats column: strokes.
  ///
  /// In fr, this message translates to:
  /// **'coups'**
  String get gameStatStrokes;

  /// Stats column: targets hit.
  ///
  /// In fr, this message translates to:
  /// **'cibles'**
  String get gameStatTargets;

  /// Stats column: runs (Baseball).
  ///
  /// In fr, this message translates to:
  /// **'runs'**
  String get gameStatRuns;

  /// Stats column: targets missed.
  ///
  /// In fr, this message translates to:
  /// **'ratées'**
  String get gameStatMissed;

  /// Stats column: what remains.
  ///
  /// In fr, this message translates to:
  /// **'reste'**
  String get gameStatRemaining;

  /// Stats column: turns that counted (Powers of Two).
  ///
  /// In fr, this message translates to:
  /// **'tours comptés'**
  String get gameStatCountedVisits;

  /// Stats column: beers poured.
  ///
  /// In fr, this message translates to:
  /// **'bières'**
  String get gameStatBeers;

  /// Stats column: current glass.
  ///
  /// In fr, this message translates to:
  /// **'verre'**
  String get gameStatGlass;

  /// Stats column: beer spilled.
  ///
  /// In fr, this message translates to:
  /// **'renversé'**
  String get gameStatSpilled;

  /// Stats column: damage dealt.
  ///
  /// In fr, this message translates to:
  /// **'dégâts'**
  String get gameStatDamage;

  /// Stats column: lives healed.
  ///
  /// In fr, this message translates to:
  /// **'soins'**
  String get gameStatHealed;

  /// Stats column: holes sunk (Minigolf).
  ///
  /// In fr, this message translates to:
  /// **'trous rentrés'**
  String get gameStatHolesSunk;

  /// Stats column: goals scored.
  ///
  /// In fr, this message translates to:
  /// **'buts'**
  String get gameStatGoals;

  /// Stats column: own goals.
  ///
  /// In fr, this message translates to:
  /// **'csc'**
  String get gameStatOwnGoals;

  /// Stats column: territories held (Warlord).
  ///
  /// In fr, this message translates to:
  /// **'territoires'**
  String get gameStatTerritories;

  /// Stats column: forts held (Warlord).
  ///
  /// In fr, this message translates to:
  /// **'forts'**
  String get gameStatForts;

  /// Stats column: territories conquered (Warlord).
  ///
  /// In fr, this message translates to:
  /// **'conquêtes'**
  String get gameStatConquests;

  /// Stats column: pieces home (Ludo).
  ///
  /// In fr, this message translates to:
  /// **'rentrés'**
  String get gameStatHome;

  /// Stats column: captures (Ludo).
  ///
  /// In fr, this message translates to:
  /// **'captures'**
  String get gameStatCaptures;

  /// Stats column: average over the whole session.
  ///
  /// In fr, this message translates to:
  /// **'moy. session'**
  String get gameStatSessionAverage;

  /// Stats column: MPR over the whole session.
  ///
  /// In fr, this message translates to:
  /// **'MPR session'**
  String get gameStatSessionMpr;

  /// How long a game took: visits.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} volée} other{{count} volées}}'**
  String gameLengthVisits(int count);

  /// How long a game took: darts.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} fléchette} other{{count} fléchettes}}'**
  String gameLengthDarts(int count);

  /// How long a Cricket game took: rounds.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} round} other{{count} rounds}}'**
  String gameLengthRounds(int count);

  /// Word shown on a visit that went over.
  ///
  /// In fr, this message translates to:
  /// **'BUST'**
  String get gameBust;

  /// Word shown on a player who is out.
  ///
  /// In fr, this message translates to:
  /// **'OUT'**
  String get gameOut;

  /// Word shown on a Killer player who became a killer.
  ///
  /// In fr, this message translates to:
  /// **'KILLER'**
  String get gameKiller;

  /// X01 player summary: three-dart average.
  ///
  /// In fr, this message translates to:
  /// **'moy. {average}'**
  String gameSummaryAverage(String average);

  /// X01 player summary: darts thrown.
  ///
  /// In fr, this message translates to:
  /// **'{count} fl.'**
  String gameSummaryDarts(int count);

  /// X01: heading over a player’s previous visit.
  ///
  /// In fr, this message translates to:
  /// **'Dernière volée'**
  String get gameLastVisit;

  /// The bull’s eye, as a word.
  ///
  /// In fr, this message translates to:
  /// **'Bull'**
  String get boardBull;

  /// Key: the dart missed the board or the target.
  ///
  /// In fr, this message translates to:
  /// **'Raté'**
  String get boardMiss;

  /// Key: a visit that scored nothing.
  ///
  /// In fr, this message translates to:
  /// **'0 / raté'**
  String get boardMissOrZero;

  /// Ring: single.
  ///
  /// In fr, this message translates to:
  /// **'Simple'**
  String get boardSingle;

  /// Ring: double.
  ///
  /// In fr, this message translates to:
  /// **'Double'**
  String get boardDouble;

  /// Ring: treble.
  ///
  /// In fr, this message translates to:
  /// **'Triple'**
  String get boardTriple;

  /// Spoken label of the single key of a number.
  ///
  /// In fr, this message translates to:
  /// **'Simple {number}'**
  String boardSingleOf(int number);

  /// Spoken label of the double key of a number.
  ///
  /// In fr, this message translates to:
  /// **'Double {number}'**
  String boardDoubleOf(int number);

  /// Spoken label of the treble key of a number.
  ///
  /// In fr, this message translates to:
  /// **'Triple {number}'**
  String boardTripleOf(int number);

  /// Spoken label of the inner bull key.
  ///
  /// In fr, this message translates to:
  /// **'Bull, 50'**
  String get boardBullInner;

  /// Spoken label of the outer bull key.
  ///
  /// In fr, this message translates to:
  /// **'Bull extérieur, 25'**
  String get boardBullOuter;

  /// Spoken label of a Cricket cell without marks.
  ///
  /// In fr, this message translates to:
  /// **'aucune marque'**
  String get boardNoMark;

  /// Spoken label of a Cricket cell with marks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} marque} other{{count} marques}}'**
  String boardMarks(int count);

  /// Spoken label of a closed Cricket number.
  ///
  /// In fr, this message translates to:
  /// **'fermé'**
  String get boardClosed;

  /// Cricket: the round being played.
  ///
  /// In fr, this message translates to:
  /// **'Round {number}'**
  String boardCricketRound(int number);

  /// Spoken label of the drawn dartboard.
  ///
  /// In fr, this message translates to:
  /// **'Cible : touchez l’endroit où la fléchette est arrivée'**
  String get boardDartboardHint;

  /// Visit entry switch: dart by dart on keys.
  ///
  /// In fr, this message translates to:
  /// **'Fléchettes'**
  String get boardEntryDarts;

  /// Visit entry switch: touching a drawn board.
  ///
  /// In fr, this message translates to:
  /// **'Cible'**
  String get boardEntryTarget;

  /// Visit entry switch: the visit total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get boardEntryTotal;

  /// Title of a board: what is thrown at.
  ///
  /// In fr, this message translates to:
  /// **'Cible {target}'**
  String boardTarget(String target);

  /// Title of a board: the hole being played.
  ///
  /// In fr, this message translates to:
  /// **'Trou {current} / {total}'**
  String boardHole(int current, int total);

  /// Title of a board: the round being played.
  ///
  /// In fr, this message translates to:
  /// **'Manche {current} / {total}'**
  String boardRound(int current, int total);

  /// Shanghai: the number of the round.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre {number}'**
  String boardShanghaiNumber(int number);

  /// Killer: title while players pick their number.
  ///
  /// In fr, this message translates to:
  /// **'Attribution des chiffres'**
  String get boardKillerAssign;

  /// Golf: how a visit scores.
  ///
  /// In fr, this message translates to:
  /// **'La dernière fléchette compte : D 1 · T 3 · S 4 · à côté 5'**
  String get boardGolfHint;

  /// Golf: strokes if the player stops here.
  ///
  /// In fr, this message translates to:
  /// **'S’arrêter maintenant : {strokes}'**
  String boardGolfStop(String strokes);

  /// Number of strokes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} coup} other{{count} coups}}'**
  String boardStrokes(int count);

  /// Halve-It: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Une volée sans touche divise le score par 2'**
  String get boardHalveItHint;

  /// Around the Clock: the game is over.
  ///
  /// In fr, this message translates to:
  /// **'Tour bouclé'**
  String get boardAroundDone;

  /// Around the Clock: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Dans l’ordre, n’importe quel anneau compte'**
  String get boardAroundHint;

  /// Bob’s 27: what a visit scores.
  ///
  /// In fr, this message translates to:
  /// **'Chaque touche : +{score} · aucune touche : −{score}'**
  String boardBobsHint(int score);

  /// Baseball: the inning being played.
  ///
  /// In fr, this message translates to:
  /// **'Manche {current} / {total}'**
  String boardInning(int current, int total);

  /// Baseball: an extra inning.
  ///
  /// In fr, this message translates to:
  /// **'Manche {number} · prolongation'**
  String boardInningExtra(int number);

  /// Baseball: runs per ring.
  ///
  /// In fr, this message translates to:
  /// **'Sur le {number} : simple 1 · double 2 · triple 3'**
  String boardBaseballHint(int number);

  /// Hit and Beat: no target yet.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle cible'**
  String get boardNewTarget;

  /// Hit and Beat: who sets the target.
  ///
  /// In fr, this message translates to:
  /// **'{name} fixe la cible avec son total'**
  String boardHitAndBeatSet(String name);

  /// Hit and Beat: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Faites {target} ou plus, sinon une vie de moins'**
  String boardHitAndBeatHint(int target);

  /// Powers of Two: the turn being entered.
  ///
  /// In fr, this message translates to:
  /// **'Tour : {total}'**
  String boardPowersTurn(int total);

  /// Powers of Two: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Un tour compte s’il fait 1, 2, 4, 8, 16, 32, 64 ou 128, sans dépasser ce qui reste'**
  String get boardPowersHint;

  /// Beer Tap: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Bières · verre en cours. Chaque fléchette verse son score en ml, verre de {glass} ml'**
  String boardBeerTapHint(int glass);

  /// Combat: title while players pick their number.
  ///
  /// In fr, this message translates to:
  /// **'Choix des numéros'**
  String get boardCombatAssign;

  /// Combat: whose pick it is.
  ///
  /// In fr, this message translates to:
  /// **'{name} choisit son numéro'**
  String boardCombatPick(String name);

  /// Combat: the rule.
  ///
  /// In fr, this message translates to:
  /// **'Numéro adverse : −1, −2, −3 · le vôtre : +1, +2, +3'**
  String get boardCombatHint;

  /// Radar: this round’s targets.
  ///
  /// In fr, this message translates to:
  /// **'Cibles : {spots} (1, 2 et 3 dégâts)'**
  String boardRadarHint(String spots);

  /// Minigolf: the active player holed out.
  ///
  /// In fr, this message translates to:
  /// **'{name} : balle rentrée'**
  String boardMinigolfIn(String name);

  /// Minigolf: where the hole is and what to aim at.
  ///
  /// In fr, this message translates to:
  /// **'{name} : trou à {distance} m, visez le {aim} · triple 1 m, simple 2 m, double 3 m'**
  String boardMinigolfAim(String name, String distance, int aim);

  /// Minigolf: a player whose ball is in.
  ///
  /// In fr, this message translates to:
  /// **'{name} · rentrée'**
  String boardMinigolfPlayerIn(String name);

  /// Minigolf: a player and the distance to the hole.
  ///
  /// In fr, this message translates to:
  /// **'{name} · {distance} m'**
  String boardMinigolfPlayerDistance(String name, String distance);

  /// Football: sudden death.
  ///
  /// In fr, this message translates to:
  /// **'Prolongation : le prochain but gagne'**
  String get boardFootballGolden;

  /// Football: where the ball is.
  ///
  /// In fr, this message translates to:
  /// **'Ballon au centre'**
  String get boardFootballCenter;

  /// Football: where the ball is.
  ///
  /// In fr, this message translates to:
  /// **'Ballon à {distance} du but de {name}'**
  String boardFootballBall(int distance, String name);

  /// Football: which number a side attacks.
  ///
  /// In fr, this message translates to:
  /// **'{name} · attaque le {goal}'**
  String boardFootballAttack(String name, int goal);

  /// Warlord: title while players pick their first number.
  ///
  /// In fr, this message translates to:
  /// **'Choix des départs'**
  String get boardWarlordAssign;

  /// Warlord: whose pick it is.
  ///
  /// In fr, this message translates to:
  /// **'{name} choisit son numéro de départ'**
  String boardWarlordPick(String name);

  /// Warlord: a number held as a fort.
  ///
  /// In fr, this message translates to:
  /// **'{number} (fort)'**
  String boardWarlordFort(int number);

  /// Warlord: numbers nobody holds.
  ///
  /// In fr, this message translates to:
  /// **'À prendre : {numbers}'**
  String boardWarlordClaim(String numbers);

  /// Warlord: numbers held by others.
  ///
  /// In fr, this message translates to:
  /// **'À attaquer (triple) : {numbers}'**
  String boardWarlordAttack(String numbers);

  /// Warlord: how to build a fort.
  ///
  /// In fr, this message translates to:
  /// **'Double sur un des vôtres : fort'**
  String get boardWarlordFortHint;

  /// Ludo: the two dice.
  ///
  /// In fr, this message translates to:
  /// **'Dés : {first} et {second}'**
  String boardHorsesDice(int first, int second);

  /// Ludo: both dice are used.
  ///
  /// In fr, this message translates to:
  /// **'Dés joués : fin de tour'**
  String get boardHorsesDone;

  /// Ludo: what to hit with one die left.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le {first} · le 6 sort un pion'**
  String boardHorsesTouchOne(int first);

  /// Ludo: what to hit with two dice left.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le {first} ou le {second} · le 6 sort un pion'**
  String boardHorsesTouchTwo(int first, int second);

  /// Ludo: the square a piece is on.
  ///
  /// In fr, this message translates to:
  /// **'case {number}'**
  String boardHorsesSquare(int number);

  /// Takes back the latest input.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la saisie'**
  String get gameInputUndo;

  /// Ends the visit and passes the turn.
  ///
  /// In fr, this message translates to:
  /// **'Fin de tour'**
  String get gameEndVisit;

  /// Tooltip of the button leaving the game.
  ///
  /// In fr, this message translates to:
  /// **'Retour au menu'**
  String get gameBackToMenu;

  /// Tooltip: brings the input back.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le clavier'**
  String get gameShowKeyboard;

  /// Tooltip: puts the input away.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le clavier (mode écran)'**
  String get gameHideKeyboard;

  /// Tooltip of the share button.
  ///
  /// In fr, this message translates to:
  /// **'Partager la session'**
  String get gameShareSession;

  /// Banner over a guest’s game when the network drops.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue : le score peut ne plus être à jour.'**
  String get gameShareOffGuest;

  /// Banner over a shared game when the network drops.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue : les autres téléphones ne suivent plus.'**
  String get gameShareOffHost;

  /// Tooltip: enter fullscreen.
  ///
  /// In fr, this message translates to:
  /// **'Plein écran'**
  String get gameFullscreen;

  /// Tooltip: leave fullscreen.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le plein écran'**
  String get gameFullscreenExit;

  /// Banner: local storage stopped accepting writes.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde interrompue — la reprise peut perdre les coups suivants.'**
  String get gamePersistFailure;

  /// Banner naming the player who takes the phone.
  ///
  /// In fr, this message translates to:
  /// **'À toi, {name} !'**
  String gameYourTurn(String name);

  /// Bar title of a guest waiting for a game.
  ///
  /// In fr, this message translates to:
  /// **'Session partagée'**
  String get gameSharedSession;

  /// A guest waits for the next game.
  ///
  /// In fr, this message translates to:
  /// **'En attente de la prochaine partie…'**
  String get gameWaitingNext;

  /// Snackbar when a device joins the shared session.
  ///
  /// In fr, this message translates to:
  /// **'Un appareil a rejoint la session'**
  String get gameDeviceJoined;

  /// A virtual opponent is throwing.
  ///
  /// In fr, this message translates to:
  /// **'{name} joue…'**
  String gameBotPlaying(String name);

  /// Dialog title when leaving a game in progress.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la partie ?'**
  String get gameCancelTitle;

  /// Dialog body when leaving a game in progress.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui a été joué dans cette partie sera effacé. Vous revenez au choix des joueurs et du jeu.'**
  String get gameCancelBody;

  /// Dialog: stay in the game.
  ///
  /// In fr, this message translates to:
  /// **'Continuer la partie'**
  String get gameCancelKeep;

  /// Dialog: cancel the game.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la partie'**
  String get gameCancelConfirm;

  /// Dialog title for ending the session.
  ///
  /// In fr, this message translates to:
  /// **'Terminer la session ?'**
  String get gameEndSessionTitle;

  /// Dialog body for ending the session.
  ///
  /// In fr, this message translates to:
  /// **'Elle passera dans l’historique.'**
  String get gameEndSessionBody;

  /// Dialog: keep the session going.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get gameEndSessionKeep;

  /// Dialog: end the session.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get gameEndSessionConfirm;

  /// Snackbar when a typed total is not possible.
  ///
  /// In fr, this message translates to:
  /// **'Score invalide : {score}'**
  String gameInvalidScore(int score);

  /// X01 dialog: master-out question.
  ///
  /// In fr, this message translates to:
  /// **'Dernière fléchette en double ou en triple ?'**
  String get gameFinishingMasterTitle;

  /// X01 dialog: double-out question.
  ///
  /// In fr, this message translates to:
  /// **'Dernière fléchette en double ?'**
  String get gameFinishingDoubleTitle;

  /// X01 dialog: consequence of answering no.
  ///
  /// In fr, this message translates to:
  /// **'Sinon la volée est un bust.'**
  String get gameFinishingBody;

  /// X01 dialog: answer no.
  ///
  /// In fr, this message translates to:
  /// **'Non, bust'**
  String get gameFinishingNo;

  /// X01 dialog: darts thrown at a double.
  ///
  /// In fr, this message translates to:
  /// **'Fléchettes sur un double ?'**
  String get gameDoubleDartsTitle;

  /// X01 dialog: darts the checkout took.
  ///
  /// In fr, this message translates to:
  /// **'Combien de fléchettes ?'**
  String get gameCheckoutDartsTitle;

  /// Team banner: who throws.
  ///
  /// In fr, this message translates to:
  /// **'{name} lance'**
  String gameThrows(String name);

  /// Team banner: the team’s name.
  ///
  /// In fr, this message translates to:
  /// **'Équipe {name}'**
  String gameTeam(String name);

  /// Game over: the winner of a game.
  ///
  /// In fr, this message translates to:
  /// **'{name} {members, plural, one{gagne} other{gagnent}} !'**
  String gameWinsGame(String name, int members);

  /// Game over: the winner of a leg of a match.
  ///
  /// In fr, this message translates to:
  /// **'{name} {members, plural, one{gagne} other{gagnent}} la manche'**
  String gameWinsLeg(String name, int members);

  /// Game over: the winner of a match.
  ///
  /// In fr, this message translates to:
  /// **'{name} {members, plural, one{gagne} other{gagnent}} le match !'**
  String gameWinsMatch(String name, int members);

  /// Game over: next leg of the match.
  ///
  /// In fr, this message translates to:
  /// **'Manche suivante'**
  String get gameNextLeg;

  /// Game over: same game again.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get gameRematch;

  /// Game over: change the setup for the next game.
  ///
  /// In fr, this message translates to:
  /// **'Partie suivante'**
  String get gameNextGame;

  /// Game over: reopens an X01 game.
  ///
  /// In fr, this message translates to:
  /// **'Annuler le checkout'**
  String get gameUndoCheckout;

  /// Game over: reopens a game.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la dernière saisie'**
  String get gameUndoLastEntry;

  /// Game over: ends the session.
  ///
  /// In fr, this message translates to:
  /// **'Terminer la session'**
  String get gameEndSession;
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
