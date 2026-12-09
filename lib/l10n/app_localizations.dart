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

  /// Settings: title of the look choice (dark or light).
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsThemeTitle;

  /// Settings: look choice, dark theme (the default).
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// Settings: look choice, light theme.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// Settings: look choice that follows the phone dark or light mode.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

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

  /// Home: button of the card resuming the open session.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get homeResume;

  /// Home: title of the card of the open session.
  ///
  /// In fr, this message translates to:
  /// **'Session en cours'**
  String get homeResumeCardTitle;

  /// Home: shown under the new-session button when nothing was played yet.
  ///
  /// In fr, this message translates to:
  /// **'Vos parties apparaîtront ici'**
  String get homeFirstLaunch;

  /// Home: heading of the latest ended sessions.
  ///
  /// In fr, this message translates to:
  /// **'Dernières sessions'**
  String get homeLastSessions;

  /// Bottom bar: destination with home and new session.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get navPlay;

  /// Bottom bar: destination listing ended sessions.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get navHistory;

  /// Bottom bar: destination with the statistics.
  ///
  /// In fr, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// Home: error when the open session cannot be looked up.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de vérifier une session en cours.'**
  String get homeResumeCheckFailed;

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

  /// Setup: heading of the player list.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs'**
  String get setupPlayersTitle;

  /// Setup: title of step 2, the choice of the game.
  ///
  /// In fr, this message translates to:
  /// **'Jeu'**
  String get setupStepGame;

  /// Setup: title of step 3, the rules of the game.
  ///
  /// In fr, this message translates to:
  /// **'Règles'**
  String get setupStepRules;

  /// Setup: the step shown of the three.
  ///
  /// In fr, this message translates to:
  /// **'{step}/3'**
  String setupStepCount(int step);

  /// Setup: button to the next step; count is the number of players or teams picked.
  ///
  /// In fr, this message translates to:
  /// **'Suivant ({count})'**
  String setupNext(int count);

  /// Setup: why Suivant is disabled, nobody is picked.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins un joueur'**
  String get setupNextNeedPlayer;

  /// Setup: button reading the players again after a failure.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get setupLoadRetry;

  /// Setup: why Aléatoire is disabled, no shown game suits the sides.
  ///
  /// In fr, this message translates to:
  /// **'Aucun jeu affiché ne convient à ces joueurs'**
  String get setupRandomNone;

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

  /// Setup: heading of the account friends among the players.
  ///
  /// In fr, this message translates to:
  /// **'Amis'**
  String get setupSectionFriends;

  /// Setup: heading of the players who played in the last 30 days.
  ///
  /// In fr, this message translates to:
  /// **'Récents'**
  String get setupSectionRecent;

  /// Setup: heading of the folded section with the other players, and how many.
  ///
  /// In fr, this message translates to:
  /// **'Autres joueurs ({count})'**
  String setupSectionOthers(int count);

  /// Setup: label of the search field among the other players.
  ///
  /// In fr, this message translates to:
  /// **'Chercher un joueur'**
  String get setupSearchLabel;

  /// Setup: shown when the search matches no player.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur trouvé'**
  String get setupSearchNone;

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

  /// Setup: chip picking a random game.
  ///
  /// In fr, this message translates to:
  /// **'Aléatoire'**
  String get setupRandom;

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

  /// Setup: label of the badge on a player who has an account (a friend, or the signed-in person).
  ///
  /// In fr, this message translates to:
  /// **'A un compte'**
  String get setupHasAccount;

  /// Setup: a player name is empty.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est vide'**
  String get setupNameEmpty;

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
  /// **'Règles du jeu'**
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
  /// **'Commencer'**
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

  /// Settings: heading of the section about how games are played.
  ///
  /// In fr, this message translates to:
  /// **'Partie'**
  String get settingsPlayTitle;

  /// Settings: how an X01 visit opens, as its total or dart by dart.
  ///
  /// In fr, this message translates to:
  /// **'Saisie des scores (X01)'**
  String get settingsX01Entry;

  /// Settings: explains that the in-game entry switch leaves this setting alone.
  ///
  /// In fr, this message translates to:
  /// **'Le choix fait pendant une partie ne change pas ce réglage'**
  String get settingsX01EntryHint;

  /// Settings: where a new cricket game is entered, on the board or on a keypad.
  ///
  /// In fr, this message translates to:
  /// **'Saisie au Cricket'**
  String get settingsCricketEntry;

  /// Settings: cricket entry on the keys next to each number of the board.
  ///
  /// In fr, this message translates to:
  /// **'Clavier'**
  String get settingsCricketEntryKeyboard;

  /// Settings: start score and out rule a new X01 game opens on.
  ///
  /// In fr, this message translates to:
  /// **'Règles X01 par défaut'**
  String get settingsX01Defaults;

  /// Settings: switch for the checkout route shown on the scoreboard.
  ///
  /// In fr, this message translates to:
  /// **'Suggestions de sortie'**
  String get settingsCheckoutHints;

  /// Settings: explains the checkout suggestions.
  ///
  /// In fr, this message translates to:
  /// **'Propose comment finir sur le tableau des scores'**
  String get settingsCheckoutHintsHint;

  /// Settings: switch for the vibration on each dart or visit entered.
  ///
  /// In fr, this message translates to:
  /// **'Vibration à chaque lancer'**
  String get settingsHaptic;

  /// Settings: switch to keep the screen on during a game.
  ///
  /// In fr, this message translates to:
  /// **'Écran toujours allumé'**
  String get settingsKeepScreenOn;

  /// Settings: switch offering the Cible entry (touching a drawn board) in the game.
  ///
  /// In fr, this message translates to:
  /// **'Saisie sur la cible'**
  String get settingsBoardEntry;

  /// Settings: explains the board entry switch.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute « Cible » au choix de saisie en partie'**
  String get settingsBoardEntryHint;

  /// Settings: switch to ask before the session is ended. Back during a game always asks.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer avant de terminer la session'**
  String get settingsConfirmGameEnd;

  /// Settings: the side of the screen the buttons are on, for left-handed players.
  ///
  /// In fr, this message translates to:
  /// **'Côté des boutons'**
  String get settingsInputSide;

  /// Settings: explains that the side only matters when the screen is split in two.
  ///
  /// In fr, this message translates to:
  /// **'Écran en paysage : les boutons passent d’un côté à l’autre'**
  String get settingsInputSideHint;

  /// Settings: buttons on the right.
  ///
  /// In fr, this message translates to:
  /// **'Droite'**
  String get settingsInputSideRight;

  /// Settings: buttons on the left.
  ///
  /// In fr, this message translates to:
  /// **'Gauche'**
  String get settingsInputSideLeft;

  /// Settings: entry opening the list of games offered in the setup, and title of that screen.
  ///
  /// In fr, this message translates to:
  /// **'Jeux affichés'**
  String get settingsVisibleGames;

  /// Settings: how many games are offered, under the Jeux affichés entry.
  ///
  /// In fr, this message translates to:
  /// **'{shown} sur {total}'**
  String settingsVisibleGamesSummary(int shown, int total);

  /// Settings: explains the games list; at least one stays ticked.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les jeux cochés sont proposés au choix du jeu et à Aléatoire. Au moins un jeu doit rester affiché.'**
  String get settingsVisibleGamesHint;

  /// Settings: heading of the app version.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsVersionTitle;

  /// Settings: heading of the bug report, feature request and privacy entries.
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get settingsHelpTitle;

  /// Settings: opens a new bug report on the project tracker.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un bug'**
  String get settingsReportBug;

  /// Settings: opens a new feature request on the project tracker.
  ///
  /// In fr, this message translates to:
  /// **'Proposer une fonctionnalité'**
  String get settingsRequestFeature;

  /// Settings: a link could not be opened.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir {url}'**
  String settingsLinkFailed(String url);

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
  /// **'8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole'**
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

  /// Account: password field error when the new password breaks the policy.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole.'**
  String get accountPasswordWeak;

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
  /// **'Mot de passe trop faible : 8 caractères minimum, avec une minuscule, une majuscule, un chiffre et un symbole.'**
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

  /// Account: own player not here yet.
  ///
  /// In fr, this message translates to:
  /// **'En attente de synchronisation…'**
  String get accountOwnPlayerWaiting;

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
  /// **'Votre compte, et l’historique et les statistiques qu’il garde, seront effacés définitivement de nos serveurs. Cet appareil garde sa copie. Les sessions déjà partagées avec des amis restent visibles pour eux, en lecture seule, avec les noms et les scores que vous avez saisis.'**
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

  /// Key: confirm the typed visit total.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get keypadOk;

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

  /// Cricket board: a player's marks per round so far, under their name.
  ///
  /// In fr, this message translates to:
  /// **'MPR {mpr}'**
  String boardCricketMpr(String mpr);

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

  /// Game over: the best score is shared, nobody is shown as the only winner.
  ///
  /// In fr, this message translates to:
  /// **'Égalité'**
  String get gameTie;

  /// Game over and session detail: the sides sharing a win on a tie.
  ///
  /// In fr, this message translates to:
  /// **'Victoire partagée : {names}'**
  String gameTieShared(String names);

  /// Game over: next leg of the match.
  ///
  /// In fr, this message translates to:
  /// **'Manche suivante'**
  String get gameNextLeg;

  /// Game over: same game again.
  ///
  /// In fr, this message translates to:
  /// **'Revanche'**
  String get gameRematch;

  /// Game over: change the setup for the next game.
  ///
  /// In fr, this message translates to:
  /// **'Autre jeu'**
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

  /// Rules of X01: starting score and what a visit does.
  ///
  /// In fr, this message translates to:
  /// **'Chaque joueur part de {startScore} points. À son tour, il lance 3 fléchettes et on retire leur total de son score.'**
  String rulesX01Start(int startScore);

  /// Rules of X01: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Le premier qui arrive exactement à 0 gagne.'**
  String get rulesX01Win;

  /// Rules of X01 with a straight-out finish: which dart may finish.
  ///
  /// In fr, this message translates to:
  /// **'On peut finir avec n’importe quelle fléchette.'**
  String get rulesX01StraightOut;

  /// Rules of X01 with a straight-out finish: what a bust is.
  ///
  /// In fr, this message translates to:
  /// **'Si un tour fait descendre en dessous de 0, il est annulé : le joueur garde le score qu’il avait avant ce tour.'**
  String get rulesX01StraightBust;

  /// Rules of X01 with a double-out finish: which dart may finish.
  ///
  /// In fr, this message translates to:
  /// **'Pour finir, la dernière fléchette doit être un double (l’anneau extérieur de la cible). Le plein centre compte comme un double.'**
  String get rulesX01DoubleOut;

  /// Rules of X01 with a double-out finish: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : il reste 40, il faut un double 20.'**
  String get rulesX01DoubleOutExample;

  /// Rules of X01 with a double-out finish: what a bust is.
  ///
  /// In fr, this message translates to:
  /// **'Un tour est annulé s’il fait descendre en dessous de 0, s’il laisse exactement 1 point, ou s’il arrive à 0 sans finir sur un double. Le joueur garde alors le score qu’il avait avant ce tour.'**
  String get rulesX01DoubleOutBust;

  /// Rules of X01 with a master-out finish: which dart may finish.
  ///
  /// In fr, this message translates to:
  /// **'Pour finir, la dernière fléchette doit être un double ou un triple. Le plein centre compte comme un double.'**
  String get rulesX01MasterOut;

  /// Rules of X01 with a master-out finish: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : il reste 57, un triple 19 finit la partie.'**
  String get rulesX01MasterOutExample;

  /// Rules of X01 with a master-out finish: what a bust is.
  ///
  /// In fr, this message translates to:
  /// **'Un tour est annulé s’il fait descendre en dessous de 0, s’il laisse exactement 1 point, ou s’il arrive à 0 sur un simple. Le joueur garde alors le score qu’il avait avant ce tour.'**
  String get rulesX01MasterOutBust;

  /// Rules of X01 with double-in.
  ///
  /// In fr, this message translates to:
  /// **'Double-in : les fléchettes d’un joueur ne comptent pas tant qu’il n’a pas touché un double.'**
  String get rulesX01DoubleIn;

  /// Rules of an X01 match in sets and legs.
  ///
  /// In fr, this message translates to:
  /// **'Match : le premier à {legs} manches gagne le set, le premier à {sets} sets gagne le match.'**
  String rulesX01MatchSets(int legs, int sets);

  /// Rules of an X01 match in legs only.
  ///
  /// In fr, this message translates to:
  /// **'Match : le premier à {legs} manches gagne.'**
  String rulesX01MatchLegs(int legs);

  /// Rules of an X01 match: who starts each leg.
  ///
  /// In fr, this message translates to:
  /// **'Le joueur qui commence change à chaque manche.'**
  String get rulesX01LegStarter;

  /// Rules of Cricket: the numbers in play.
  ///
  /// In fr, this message translates to:
  /// **'On ne joue que sur 7 numéros : 20, 19, 18, 17, 16, 15 et le centre de la cible (bull).'**
  String get rulesCricketNumbers;

  /// Rules of Cricket: marks per dart.
  ///
  /// In fr, this message translates to:
  /// **'Une fléchette dans un de ces numéros lui donne des marques : 1 pour un simple, 2 pour un double, 3 pour un triple. Au centre : 1 pour l’anneau, 2 pour le plein centre.'**
  String get rulesCricketMarks;

  /// Rules of Cricket: what closed means.
  ///
  /// In fr, this message translates to:
  /// **'Un numéro est fermé quand un joueur y a 3 marques.'**
  String get rulesCricketClosed;

  /// Rules of standard Cricket: scoring.
  ///
  /// In fr, this message translates to:
  /// **'Quand vous avez fermé un numéro, chaque marque en plus dessus vous rapporte sa valeur en points (25 pour le centre), tant qu’au moins un adversaire ne l’a pas fermé.'**
  String get rulesCricketStdScoring;

  /// Rules of standard Cricket: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 vous rapporte 60 points.'**
  String get rulesCricketStdExample;

  /// Rules of standard Cricket: a number closed by all.
  ///
  /// In fr, this message translates to:
  /// **'Un numéro fermé par tout le monde ne rapporte plus rien.'**
  String get rulesCricketStdDead;

  /// Rules of standard Cricket: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Pour gagner, il faut avoir fermé les 7 numéros et avoir au moins autant de points que chaque adversaire. Si vous avez tout fermé en étant derrière aux points, il faut continuer à marquer.'**
  String get rulesCricketStdWin;

  /// Rules of cut-throat Cricket: scoring.
  ///
  /// In fr, this message translates to:
  /// **'Quand vous avez fermé un numéro, chaque marque en plus dessus donne sa valeur en points (25 pour le centre) à chaque adversaire qui ne l’a pas fermé. Les points sont une pénalité.'**
  String get rulesCricketCutScoring;

  /// Rules of cut-throat Cricket: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : vous avez fermé le 20, pas votre adversaire. Un triple 20 lui donne 60 points.'**
  String get rulesCricketCutExample;

  /// Rules of cut-throat Cricket: a number closed by all.
  ///
  /// In fr, this message translates to:
  /// **'Un numéro fermé par tout le monde ne donne plus rien.'**
  String get rulesCricketCutDead;

  /// Rules of cut-throat Cricket: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Pour gagner, il faut avoir fermé les 7 numéros et avoir au plus autant de points que chaque adversaire. Si vous avez tout fermé en ayant plus de points qu’un autre, il faut continuer à lui en donner.'**
  String get rulesCricketCutWin;

  /// Rules of Shanghai: number of rounds and the numbers.
  ///
  /// In fr, this message translates to:
  /// **'La partie se joue en {count} manches, une par numéro, du {first} au {last} dans l’ordre.'**
  String rulesShanghaiRounds(int count, int first, int last);

  /// Rules of Shanghai: what a dart is worth.
  ///
  /// In fr, this message translates to:
  /// **'À chaque manche, chacun lance 3 fléchettes. Seules celles dans le numéro de la manche comptent : un simple vaut le numéro, un double 2 fois le numéro, un triple 3 fois.'**
  String get rulesShanghaiDarts;

  /// Rules of Shanghai: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : à la manche du 5, un simple vaut 5 points, un double 10, un triple 15. Une fléchette ailleurs vaut 0.'**
  String get rulesShanghaiExample;

  /// Rules of Shanghai with the instant win.
  ///
  /// In fr, this message translates to:
  /// **'Shanghai : un joueur qui met un simple, un double et un triple du numéro dans le même tour gagne la partie immédiatement.'**
  String get rulesShanghaiInstant;

  /// Rules of Shanghai: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après la dernière manche, le plus de points gagne.'**
  String get rulesShanghaiEnd;

  /// Rules of Killer: players, numbers and lives.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins {min} joueurs. Chacun choisit un numéro de 1 à 20 et part avec {lives} vies.'**
  String rulesKillerSetup(int min, int lives);

  /// Rules of Killer: only doubles count.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les doubles comptent : l’anneau extérieur de la cible.'**
  String get rulesKillerDoubles;

  /// Rules of Killer: becoming a Killer with one double.
  ///
  /// In fr, this message translates to:
  /// **'Pour devenir Killer, il faut toucher le double de son propre numéro.'**
  String get rulesKillerBecomeOne;

  /// Rules of Killer: becoming a Killer with several doubles.
  ///
  /// In fr, this message translates to:
  /// **'Pour devenir Killer, il faut toucher {count} fois le double de son propre numéro.'**
  String rulesKillerBecomeMany(int count);

  /// Rules of Killer: what a Killer does.
  ///
  /// In fr, this message translates to:
  /// **'Un Killer enlève une vie à un adversaire chaque fois qu’il touche le double du numéro de cet adversaire.'**
  String get rulesKillerTakes;

  /// Rules of Killer: before becoming a Killer.
  ///
  /// In fr, this message translates to:
  /// **'Tant qu’on n’est pas Killer, on ne peut enlever de vie à personne.'**
  String get rulesKillerNotYet;

  /// Rules of Killer: the penalty for hitting one’s own double.
  ///
  /// In fr, this message translates to:
  /// **'Attention : un Killer qui touche le double de son propre numéro perd lui-même une vie.'**
  String get rulesKillerSelf;

  /// Rules of Killer: elimination and winning.
  ///
  /// In fr, this message translates to:
  /// **'À 0 vie, un joueur est éliminé. Le dernier en vie gagne.'**
  String get rulesKillerEnd;

  /// Rules of Halve-It: starting score.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde part de {score}.'**
  String rulesHalveItStart(int score);

  /// Rules of Halve-It: the rounds and their targets.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} manches, chacune avec sa cible, dans cet ordre : 20, 16, double 7, 14, triple 10, 17, puis le centre.'**
  String rulesHalveItRounds(int count);

  /// Rules of Halve-It: what a round is.
  ///
  /// In fr, this message translates to:
  /// **'À chaque manche, chacun lance 3 fléchettes sur la cible. Chaque fléchette dedans ajoute sa valeur au score.'**
  String get rulesHalveItDarts;

  /// Rules of Halve-It: what a dart is worth on each target.
  ///
  /// In fr, this message translates to:
  /// **'Sur 20, 16, 14 et 17, tout le numéro compte : un double 20 vaut 40. Sur « double 7 », seul le double compte (14 points) ; sur « triple 10 », seul le triple (30 points). Au centre : 25 pour l’anneau, 50 pour le plein centre.'**
  String get rulesHalveItValues;

  /// Rules of Halve-It: the halving.
  ///
  /// In fr, this message translates to:
  /// **'Si aucune des 3 fléchettes ne touche la cible, le score du joueur est divisé par 2, arrondi au-dessus : 45 devient 23.'**
  String get rulesHalveItHalve;

  /// Rules of Halve-It: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après le centre, le plus de points gagne.'**
  String get rulesHalveItEnd;

  /// Rules of Golf: holes and their numbers.
  ///
  /// In fr, this message translates to:
  /// **'On joue {holes} trous. Le trou 1 se joue sur le numéro 1, le trou 2 sur le 2, et ainsi de suite.'**
  String rulesGolfHoles(int holes);

  /// Rules of Golf: darts per hole.
  ///
  /// In fr, this message translates to:
  /// **'À chaque trou, un joueur a jusqu’à 3 fléchettes. Il peut s’arrêter après n’importe laquelle : seule la dernière lancée compte, même si elle est moins bonne que les précédentes.'**
  String get rulesGolfDarts;

  /// Rules of Golf: strokes per dart.
  ///
  /// In fr, this message translates to:
  /// **'La dernière fléchette donne le nombre de coups : dans le double du numéro, 1 coup ; dans le triple, 3 coups ; dans un simple, 4 coups ; à côté du numéro, {miss} coups.'**
  String rulesGolfStrokes(int miss);

  /// Rules of Golf: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après le dernier trou, le moins de coups gagne.'**
  String get rulesGolfEnd;

  /// Rules of Around the Clock: the order of the numbers.
  ///
  /// In fr, this message translates to:
  /// **'Il faut toucher les numéros 1, 2, 3… jusqu’à 20, dans l’ordre.'**
  String get rulesClockOrder;

  /// Rules of Around the Clock finishing on the bull: the order of the numbers.
  ///
  /// In fr, this message translates to:
  /// **'Il faut toucher les numéros 1, 2, 3… jusqu’à 20, dans l’ordre, puis le centre de la cible.'**
  String get rulesClockOrderBull;

  /// Rules of Around the Clock: aiming.
  ///
  /// In fr, this message translates to:
  /// **'On vise le même numéro tant qu’on ne l’a pas touché. Simple, double ou triple, peu importe : une fléchette dedans valide le numéro.'**
  String get rulesClockAim;

  /// Rules of Around the Clock: moving on to the next number.
  ///
  /// In fr, this message translates to:
  /// **'Dès qu’un numéro est touché, on vise le suivant, même au milieu de son tour de 3 fléchettes.'**
  String get rulesClockNext;

  /// Rules of Around the Clock: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Le premier arrivé au bout gagne tout de suite.'**
  String get rulesClockWin;

  /// Rules of Bob’s 27: starting score.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde part de {score} points.'**
  String rulesBobsStart(int score);

  /// Rules of Bob’s 27: the rounds.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {count} manches : double 1, double 2… jusqu’au double 20, puis le plein centre. À chaque manche, chacun lance 3 fléchettes sur le double de la manche.'**
  String rulesBobsRounds(int count);

  /// Rules of Bob’s 27: darts that hit.
  ///
  /// In fr, this message translates to:
  /// **'Chaque fléchette dans le double ajoute sa valeur. Exemple au double 6 : une fléchette dedans donne 12 points, deux en donnent 24.'**
  String get rulesBobsHit;

  /// Rules of Bob’s 27: a round with no hit.
  ///
  /// In fr, this message translates to:
  /// **'Si aucune des 3 fléchettes n’est dedans, on retire la valeur du double une seule fois : 12 points en moins au double 6.'**
  String get rulesBobsMiss;

  /// Rules of Bob’s 27: the bullseye round.
  ///
  /// In fr, this message translates to:
  /// **'Au plein centre, chaque fléchette dedans donne 50 points ; aucune, 50 points en moins.'**
  String get rulesBobsBull;

  /// Rules of Bob’s 27: elimination.
  ///
  /// In fr, this message translates to:
  /// **'Un joueur qui tombe à 0 ou moins est éliminé.'**
  String get rulesBobsOut;

  /// Rules of Bob’s 27: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après le centre, le plus haut score gagne. Si tout le monde est éliminé avant, le dernier éliminé gagne.'**
  String get rulesBobsEnd;

  /// Rules of Count Up: starting score.
  ///
  /// In fr, this message translates to:
  /// **'Tout le monde part de 0.'**
  String get rulesCountUpStart;

  /// Rules of Count Up: the rounds.
  ///
  /// In fr, this message translates to:
  /// **'On joue {rounds} manches. À chaque manche, chacun lance 3 fléchettes et ajoute leur total à son score.'**
  String rulesCountUpRounds(int rounds);

  /// Rules of Count Up: what a dart is worth.
  ///
  /// In fr, this message translates to:
  /// **'Chaque fléchette vaut ce qu’elle touche : un triple 20 vaut 60, l’anneau du centre 25, le plein centre 50.'**
  String get rulesCountUpValue;

  /// Rules of Count Up: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après la dernière manche, le plus gros total gagne.'**
  String get rulesCountUpEnd;

  /// Rules of Baseball: the innings.
  ///
  /// In fr, this message translates to:
  /// **'On joue {count} manches. La manche 1 se joue sur le numéro 1, la manche 2 sur le 2, et ainsi de suite.'**
  String rulesBaseballInnings(int count);

  /// Rules of Baseball: runs per dart.
  ///
  /// In fr, this message translates to:
  /// **'À chaque manche, chacun lance 3 fléchettes. Dans le numéro de la manche, un simple donne 1 point (un « run »), un double 2, un triple 3. Une fléchette ailleurs ne donne rien.'**
  String get rulesBaseballRuns;

  /// Rules of Baseball: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après la manche {count}, le plus de runs gagne.'**
  String rulesBaseballEnd(int count);

  /// Rules of Baseball: extra innings.
  ///
  /// In fr, this message translates to:
  /// **'S’il y a égalité en tête, on joue une manche de plus sur le numéro suivant (10, puis 11…) jusqu’à ce que quelqu’un soit devant, au plus tard au {last}.'**
  String rulesBaseballTie(int last);

  /// Rules of Hit and Beat: players and lives.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 2 joueurs. Chacun commence avec {lives} vies.'**
  String rulesHitBeatLives(int lives);

  /// Rules of Hit and Beat: the first target.
  ///
  /// In fr, this message translates to:
  /// **'Le premier joueur lance 3 fléchettes : son total devient la cible.'**
  String get rulesHitBeatFirst;

  /// Rules of Hit and Beat: beating the target.
  ///
  /// In fr, this message translates to:
  /// **'Le suivant doit faire au moins autant. S’il y arrive, son total devient la nouvelle cible pour le joueur d’après.'**
  String get rulesHitBeatNext;

  /// Rules of Hit and Beat: failing to beat the target.
  ///
  /// In fr, this message translates to:
  /// **'S’il fait moins, il perd une vie, et le joueur suivant fixe une nouvelle cible avec son propre total.'**
  String get rulesHitBeatFail;

  /// Rules of Hit and Beat: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : Ana fait 45, Bob doit faire 45 ou plus. Il fait 60 : Carla doit faire 60 ou plus.'**
  String get rulesHitBeatExample;

  /// Rules of Hit and Beat: elimination and winning.
  ///
  /// In fr, this message translates to:
  /// **'Un joueur sans vie est éliminé. Le dernier joueur qui a encore des vies gagne.'**
  String get rulesHitBeatEnd;

  /// Rules of Powers of Two: starting score.
  ///
  /// In fr, this message translates to:
  /// **'Chaque joueur part de {start} et doit descendre exactement à 0.'**
  String rulesPowersStart(int start);

  /// Rules of Powers of Two: which totals count.
  ///
  /// In fr, this message translates to:
  /// **'À son tour, il lance 3 fléchettes. Leur total n’est retiré que si c’est une puissance de deux : 1, 2, 4, 8, 16, 32, 64 ou 128.'**
  String get rulesPowersTotal;

  /// Rules of Powers of Two: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : 32 est retiré, 30 ne compte pas.'**
  String get rulesPowersExample;

  /// Rules of Powers of Two: a total that is too big.
  ///
  /// In fr, this message translates to:
  /// **'Un total plus grand que ce qui reste ne compte pas non plus.'**
  String get rulesPowersTooBig;

  /// Rules of Powers of Two: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Le premier à arriver exactement à 0 gagne.'**
  String get rulesPowersWin;

  /// Rules of Beer Tap: pouring.
  ///
  /// In fr, this message translates to:
  /// **'Chaque fléchette verse son score en millilitres dans un verre de {glass} ml : un triple 20 verse 60 ml, le plein centre 50 ml.'**
  String rulesBeerPour(int glass);

  /// Rules of Beer Tap: a full glass.
  ///
  /// In fr, this message translates to:
  /// **'Quand le verre atteint {glass} ml, c’est une bière, et on commence un verre vide.'**
  String rulesBeerFull(int glass);

  /// Rules of Beer Tap: spilling.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui dépasse le bord est renversé : il ne passe pas dans le verre suivant. Exemple : à 480 ml, un triple 20 donne une bière et renverse 40 ml.'**
  String get rulesBeerSpill;

  /// Rules of Beer Tap: the rounds.
  ///
  /// In fr, this message translates to:
  /// **'On joue {rounds} manches de 3 fléchettes.'**
  String rulesBeerRounds(int rounds);

  /// Rules of Beer Tap: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après la dernière manche, le plus de bières gagne. À égalité, le verre le plus plein l’emporte.'**
  String get rulesBeerEnd;

  /// Rules of Combat: players, numbers and lives.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 2 joueurs. Chacun choisit un numéro de 1 à 20, différent des autres, et commence avec {lives} vies.'**
  String rulesCombatSetup(int lives);

  /// Rules of Combat: hitting an opponent.
  ///
  /// In fr, this message translates to:
  /// **'Toucher le numéro d’un adversaire lui enlève des vies : 1 pour un simple, 2 pour un double, 3 pour un triple.'**
  String get rulesCombatHit;

  /// Rules of Combat: hitting one’s own number.
  ///
  /// In fr, this message translates to:
  /// **'Toucher son propre numéro redonne autant de vies, sans dépasser {lives}. Un numéro que personne n’a choisi ne fait rien.'**
  String rulesCombatHeal(int lives);

  /// Rules of Combat: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : Ana a le 20, Bob le 19. Ana touche un double 19 : Bob perd 2 vies. Bob touche un simple 19 : il en regagne 1.'**
  String get rulesCombatExample;

  /// Rules of Combat: elimination and winning.
  ///
  /// In fr, this message translates to:
  /// **'Un joueur sans vie est éliminé et son numéro ne compte plus. Le dernier debout gagne, dès la fléchette qui élimine l’avant-dernier.'**
  String get rulesCombatEnd;

  /// Rules of Radar: the targets.
  ///
  /// In fr, this message translates to:
  /// **'À chaque manche, le radar désigne trois cibles, les mêmes pour tous : un simple, un double et un triple, sur trois numéros différents.'**
  String get rulesRadarTargets;

  /// Rules of Radar: damage and example.
  ///
  /// In fr, this message translates to:
  /// **'Chaque fléchette dans une cible fait des dégâts : 1 pour le simple, 2 pour le double, 3 pour le triple. Ailleurs, rien. Exemple : si le radar montre 7, D12 et T3, un triple 3 fait 3 dégâts, un simple 12 aucun.'**
  String get rulesRadarDamage;

  /// Rules of Radar: hitting a target again.
  ///
  /// In fr, this message translates to:
  /// **'Une même cible peut être touchée plusieurs fois dans la manche.'**
  String get rulesRadarRepeat;

  /// Rules of Radar: the rounds.
  ///
  /// In fr, this message translates to:
  /// **'Les cibles changent à chaque manche, tirées au hasard au lancement de la partie. On joue {rounds} manches de 3 fléchettes.'**
  String rulesRadarRandom(int rounds);

  /// Rules of Radar: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après la dernière manche, le plus de dégâts gagne. À égalité, le premier dans l’ordre de jeu l’emporte.'**
  String get rulesRadarEnd;

  /// Rules of Minigolf: the course.
  ///
  /// In fr, this message translates to:
  /// **'Le parcours compte {holes} trous. Chaque balle part du départ ; l’écran dit à quelle distance est le trou et quel numéro viser.'**
  String rulesMinigolfCourse(int holes);

  /// Rules of Minigolf: direction of a stroke.
  ///
  /// In fr, this message translates to:
  /// **'Chaque fléchette est un coup. Le numéro touché donne la direction, comme une boussole : le 20 vers le haut, le 6 à droite, le 3 vers le bas, le 11 à gauche.'**
  String get rulesMinigolfDirection;

  /// Rules of Minigolf: length of a stroke.
  ///
  /// In fr, this message translates to:
  /// **'L’anneau donne la longueur : triple 1 m, simple 2 m, double 3 m. Une balle qui s’arrête à 50 cm du trou ou moins tombe dedans.'**
  String get rulesMinigolfLength;

  /// Rules of Minigolf: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : le trou est 4 m plus haut. Un double 20 (3 m) puis un triple 20 (1 m) rentrent la balle ; un double 20 puis un simple 20 la font passer 1 m trop loin.'**
  String get rulesMinigolfExample;

  /// Rules of Minigolf: the putt.
  ///
  /// In fr, this message translates to:
  /// **'Le centre (25 ou 50) est un putt : il rentre la balle si elle est à 2 m du trou ou moins, sinon elle ne bouge pas. Une fléchette ratée compte un coup.'**
  String get rulesMinigolfPutt;

  /// Rules of Minigolf: playing order.
  ///
  /// In fr, this message translates to:
  /// **'Chacun joue le trou à son tour, une volée à la fois, jusqu’à ce que tout le monde ait fini. Une volée arrêtée avant 3 fléchettes compte quand même 3 coups, sauf si la balle est rentrée.'**
  String get rulesMinigolfTurns;

  /// Rules of Minigolf: the stroke cap per hole.
  ///
  /// In fr, this message translates to:
  /// **'Après {visits} volées sur un trou, une balle pas rentrée compte {max} coups.'**
  String rulesMinigolfMax(int visits, int max);

  /// Rules of Minigolf: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après le dernier trou, le moins de coups gagne. À égalité, le premier dans l’ordre de jeu l’emporte.'**
  String get rulesMinigolfEnd;

  /// Rules of Football: the pitch.
  ///
  /// In fr, this message translates to:
  /// **'Deux joueurs ou deux équipes. Le ballon part du centre du terrain, à {goal} cases de chaque but.'**
  String rulesFootballPitch(int goal);

  /// Rules of Football: attacking directions.
  ///
  /// In fr, this message translates to:
  /// **'Le premier camp attaque vers le haut de la cible (le 20), le second vers le bas (le 3).'**
  String get rulesFootballDirection;

  /// Rules of Football: which numbers push the ball which way.
  ///
  /// In fr, this message translates to:
  /// **'Une fléchette dans la moitié haute (14, 9, 12, 5, 20, 1, 18, 4, 13) pousse le ballon vers le haut ; dans la moitié basse (10, 15, 2, 17, 3, 19, 7, 16, 8), vers le bas. Le 6 et le 11 ne le bougent pas.'**
  String get rulesFootballZones;

  /// Rules of Football: how far a dart pushes the ball.
  ///
  /// In fr, this message translates to:
  /// **'Un simple le pousse d’une case, un double de deux, un triple de trois. Le centre le pousse vers le but que vous attaquez : 1 case pour le 25, 2 pour le 50.'**
  String get rulesFootballPush;

  /// Rules of Football: goals.
  ///
  /// In fr, this message translates to:
  /// **'Un ballon qui atteint un but marque pour le camp qui attaque ce but, même poussé par l’adversaire (but contre son camp). Il revient alors au centre.'**
  String get rulesFootballGoal;

  /// Rules of Football: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : le premier camp fait triple 20 puis triple 5 : le ballon avance de 6 cases, c’est but.'**
  String get rulesFootballExample;

  /// Rules of Football: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Après {rounds} manches, le plus de buts gagne. À égalité, on continue : le prochain but gagne.'**
  String rulesFootballEnd(int rounds);

  /// Rules of Warlord: players and starting territory.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 2 joueurs. Chacun choisit d’abord un numéro de départ, son premier territoire.'**
  String get rulesWarlordStart;

  /// Rules of Warlord: neighbouring numbers.
  ///
  /// In fr, this message translates to:
  /// **'Les voisins d’un numéro sont les deux numéros à côté sur la cible : le 20 est entre le 5 et le 1.'**
  String get rulesWarlordNeighbours;

  /// Rules of Warlord: taking a free territory.
  ///
  /// In fr, this message translates to:
  /// **'N’importe quelle fléchette sur un numéro libre, voisin d’un de vos territoires, le prend.'**
  String get rulesWarlordClaim;

  /// Rules of Warlord: fortifying.
  ///
  /// In fr, this message translates to:
  /// **'Un double sur un de vos territoires le fortifie.'**
  String get rulesWarlordFortify;

  /// Rules of Warlord: attacking an opponent.
  ///
  /// In fr, this message translates to:
  /// **'Un triple sur le territoire d’un adversaire, voisin d’un des vôtres, le prend. S’il est fortifié, un premier triple casse la fortification, un second le prend.'**
  String get rulesWarlordAttack;

  /// Rules of Warlord: throws that do nothing, with an example.
  ///
  /// In fr, this message translates to:
  /// **'Tout autre coup ne fait rien, le centre compris. Exemple : Ana tient le 20. Un simple 1 lui donne le 1, puis un simple 18 le 18. Un 6 ne fait rien : il n’est voisin d’aucun de ses territoires.'**
  String get rulesWarlordNothing;

  /// Rules of Warlord: elimination.
  ///
  /// In fr, this message translates to:
  /// **'Un joueur sans territoire est éliminé.'**
  String get rulesWarlordOut;

  /// Rules of Warlord: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'On gagne tout de suite avec {majority} territoires, ou en restant seul. Sinon, après {rounds} manches, le plus de territoires gagne, puis le plus de fortifications, puis le premier dans l’ordre de jeu.'**
  String rulesWarlordEnd(int majority, int rounds);

  /// Rules of Ludo: players and pieces.
  ///
  /// In fr, this message translates to:
  /// **'De 2 à 4 joueurs, avec {pieces} pions chacun, tous à l’écurie au départ.'**
  String rulesHorsesSetup(int pieces);

  /// Rules of Ludo: the track.
  ///
  /// In fr, this message translates to:
  /// **'La piste fait le tour de la cible en {track} cases ; chaque joueur part d’un endroit différent.'**
  String rulesHorsesTrack(int track);

  /// Rules of Ludo: the dice.
  ///
  /// In fr, this message translates to:
  /// **'À chaque volée, l’écran lance deux dés. Une fléchette sur un numéro égal à un dé joue ce dé ; simple, double ou triple, c’est pareil. Chaque dé ne se joue qu’une fois.'**
  String get rulesHorsesDice;

  /// Rules of Ludo: sixes and moving pieces.
  ///
  /// In fr, this message translates to:
  /// **'Un 6 sort un pion de l’écurie s’il en reste. Sinon, le dé fait avancer votre pion le plus avancé d’autant de cases. Sans pion sur la piste, un autre dé ne fait rien.'**
  String get rulesHorsesSix;

  /// Rules of Ludo: reaching home.
  ///
  /// In fr, this message translates to:
  /// **'Un pion qui dépasse la dernière case est rentré.'**
  String get rulesHorsesHome;

  /// Rules of Ludo: capturing.
  ///
  /// In fr, this message translates to:
  /// **'Un pion qui s’arrête sur la case d’un pion adverse le renvoie à son écurie.'**
  String get rulesHorsesCapture;

  /// Rules of Ludo: example.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : les dés font 6 et 3. Un simple 6 sort un pion, puis un triple 3 le fait avancer de 3 cases. Un 5 ne fait rien.'**
  String get rulesHorsesExample;

  /// Rules of Ludo: how the game is won.
  ///
  /// In fr, this message translates to:
  /// **'Le premier à rentrer ses {pieces} pions gagne.'**
  String rulesHorsesEnd(int pieces);

  /// History: screen title.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get historyTitle;

  /// History: shown when no session has ended.
  ///
  /// In fr, this message translates to:
  /// **'Aucune session pour l’instant'**
  String get historyEmpty;

  /// History: error when the list cannot be loaded.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger l’historique.'**
  String get historyLoadError;

  /// History: menu item and confirm button erasing every session.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get historyClearAll;

  /// History: accessibility label of the icon on a session with team games.
  ///
  /// In fr, this message translates to:
  /// **'Avec des parties en équipe'**
  String get historyTeamGames;

  /// History: number of games in a session.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} partie} other{{count} parties}}'**
  String historyGamesCount(int count);

  /// History: title of the dialog deleting a session.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette session ?'**
  String get historyDeleteTitle;

  /// History: body of the dialog deleting a session, with its date and number of games.
  ///
  /// In fr, this message translates to:
  /// **'{when} · {games}. Ses parties seront effacées pour de bon.'**
  String historyDeleteBody(String when, String games);

  /// History: title of the dialog erasing every session.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer ?'**
  String get historyClearTitle;

  /// History: body of the dialog erasing every session.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{La session} other{Les {count} sessions}} de l’historique et leurs statistiques seront effacées pour de bon. Les joueurs et la session en cours restent.'**
  String historyClearBody(int count);

  /// History: error shown when deleting from the list fails.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer.'**
  String get historyDeleteFailed;

  /// Date and time pattern of a session (intl DateFormat syntax); do not translate the letters, only choose the order and separators of the language.
  ///
  /// In fr, this message translates to:
  /// **'EEE dd/MM/yyyy · HH:mm'**
  String get historyDatePattern;

  /// Session detail: tooltip of the delete button.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la session'**
  String get historyDetailDeleteTooltip;

  /// Session detail: body of the dialog deleting the session.
  ///
  /// In fr, this message translates to:
  /// **'Ses parties seront effacées pour de bon.'**
  String get historyDetailDeleteBody;

  /// Session detail: error shown when deleting fails.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer cette session.'**
  String get historyDetailDeleteFailed;

  /// Session detail: heading of the stats spanning all games.
  ///
  /// In fr, this message translates to:
  /// **'Stats de la session'**
  String get historySessionStats;

  /// Session detail: heading of a game, with its number and its rules.
  ///
  /// In fr, this message translates to:
  /// **'Partie {number} · {config}'**
  String historyGameTitle(int number, String config);

  /// Session detail: accessibility label of the icon on a team game.
  ///
  /// In fr, this message translates to:
  /// **'En équipe'**
  String get historyTeamGame;

  /// Session detail: the winner of a game.
  ///
  /// In fr, this message translates to:
  /// **'Vainqueur : {name}'**
  String historyWinner(String name);

  /// Session detail: the winning team of a game.
  ///
  /// In fr, this message translates to:
  /// **'Vainqueurs : {name}'**
  String historyWinners(String name);

  /// History: label of a session a friend recorded, with the friend's name.
  ///
  /// In fr, this message translates to:
  /// **'Partie de {name}'**
  String historyFriendSession(String name);

  /// History: label of a friend's session whose friend is no longer in the catalog.
  ///
  /// In fr, this message translates to:
  /// **'Partie d’un ami'**
  String get historyFriendSessionUnknown;

  /// History: label of a friend's session whose owner deleted their account.
  ///
  /// In fr, this message translates to:
  /// **'Compte supprimé'**
  String get historyDeletedAccount;

  /// History: hides a friend's session (button, tooltip and menu item).
  ///
  /// In fr, this message translates to:
  /// **'Masquer'**
  String get historyHide;

  /// History: snackbar after hiding a friend's session; its action is Annuler.
  ///
  /// In fr, this message translates to:
  /// **'Session masquée.'**
  String get historyHideConfirm;

  /// History: error shown when hiding or showing a friend's session fails.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de masquer cette session.'**
  String get historyHideFailed;

  /// History: entry at the bottom listing the hidden sessions, with their number.
  ///
  /// In fr, this message translates to:
  /// **'Sessions masquées ({count})'**
  String historyHiddenSessions(int count);

  /// History: shows a hidden session again.
  ///
  /// In fr, this message translates to:
  /// **'Afficher'**
  String get historyShow;

  /// Session detail: a game that did not end.
  ///
  /// In fr, this message translates to:
  /// **'Non terminée'**
  String get historyUnfinished;

  /// Statistics: screen title.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get statsTitle;

  /// Statistics: tooltip of the button choosing which players are shown.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les joueurs'**
  String get statsChoosePlayers;

  /// Statistics: error when the games cannot be loaded.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les statistiques.'**
  String get statsLoadError;

  /// Statistics: shown when no game was played.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie jouée pour l’instant'**
  String get statsEmpty;

  /// Statistics: period covering everything ever played.
  ///
  /// In fr, this message translates to:
  /// **'Global'**
  String get statsPeriodAll;

  /// Statistics: period of the last 24 hours.
  ///
  /// In fr, this message translates to:
  /// **'24 h'**
  String get statsPeriodDay;

  /// Statistics: period of the last 7 days.
  ///
  /// In fr, this message translates to:
  /// **'7 j'**
  String get statsPeriodWeek;

  /// Statistics: period of the last 30 days.
  ///
  /// In fr, this message translates to:
  /// **'30 j'**
  String get statsPeriodMonth;

  /// Statistics: filter showing solo and team games.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get statsParticipationAll;

  /// Statistics: filter showing games played alone.
  ///
  /// In fr, this message translates to:
  /// **'Solo'**
  String get statsParticipationSolo;

  /// Statistics: filter showing team games.
  ///
  /// In fr, this message translates to:
  /// **'En équipe'**
  String get statsParticipationTeam;

  /// Statistics: filter showing every X01 start score.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get statsStartScoreAll;

  /// Statistics: shown when the filters match no game.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie pour ce choix'**
  String get statsNoGames;

  /// Statistics: title of the dialog choosing which players are shown.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs affichés'**
  String get statsPlayersTitle;

  /// Statistics: players dialog, hides every player.
  ///
  /// In fr, this message translates to:
  /// **'Tout décocher'**
  String get statsUncheckAll;

  /// Statistics: players dialog, shows every player.
  ///
  /// In fr, this message translates to:
  /// **'Tout cocher'**
  String get statsCheckAll;

  /// Statistics: players dialog, confirm button.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get statsConfirm;

  /// A percentage; French puts a space before the sign.
  ///
  /// In fr, this message translates to:
  /// **'{value} %'**
  String statsPercent(int value);

  /// Statistics row: games played to the end.
  ///
  /// In fr, this message translates to:
  /// **'Parties terminées'**
  String get statsGamesPlayed;

  /// Statistics row: games won.
  ///
  /// In fr, this message translates to:
  /// **'Victoires'**
  String get statsWins;

  /// Statistics row (X01): three-dart average.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get statsAverage;

  /// Statistics row (X01): average of the first 9 darts of a leg.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne des 9 premières'**
  String get statsFirstNine;

  /// Statistics row (X01): highest visit.
  ///
  /// In fr, this message translates to:
  /// **'Meilleure volée'**
  String get statsBestVisit;

  /// Statistics row (X01): checkout rate.
  ///
  /// In fr, this message translates to:
  /// **'Checkout'**
  String get statsCheckout;

  /// Statistics row (X01): highest checkout.
  ///
  /// In fr, this message translates to:
  /// **'Meilleure finition'**
  String get statsBestCheckout;

  /// Statistics row (X01): fewest darts to win a leg.
  ///
  /// In fr, this message translates to:
  /// **'Manche la plus courte'**
  String get statsShortestLeg;

  /// Statistics value: a number of darts, short.
  ///
  /// In fr, this message translates to:
  /// **'{count} fl.'**
  String statsDartsValue(int count);

  /// Statistics row (X01): darts per leg won.
  ///
  /// In fr, this message translates to:
  /// **'Fléchettes par manche gagnée'**
  String get statsDartsPerLeg;

  /// Statistics row (X01): darts thrown.
  ///
  /// In fr, this message translates to:
  /// **'Fléchettes lancées'**
  String get statsDartsThrown;

  /// Statistics row (X01): matches played.
  ///
  /// In fr, this message translates to:
  /// **'Matchs joués'**
  String get statsMatchesPlayed;

  /// Statistics row (X01): matches won.
  ///
  /// In fr, this message translates to:
  /// **'Matchs gagnés'**
  String get statsMatchesWon;

  /// Statistics row (Cricket): most marks in a round.
  ///
  /// In fr, this message translates to:
  /// **'Meilleur round'**
  String get statsBestRound;

  /// Statistics value (Cricket): a number of marks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{{count} marque} other{{count} marques}}'**
  String statsMarksValue(int count);

  /// Statistics row (Cricket): rounds with 5 marks or more.
  ///
  /// In fr, this message translates to:
  /// **'5 marques et +'**
  String get statsFiveMarks;

  /// Statistics row (Cricket): rounds with 7 marks or more.
  ///
  /// In fr, this message translates to:
  /// **'7 marques et +'**
  String get statsSevenMarks;

  /// Statistics row (Cricket): rounds with 9 marks.
  ///
  /// In fr, this message translates to:
  /// **'9 marques'**
  String get statsNineMarks;

  /// Statistics row (Cricket): rounds per game.
  ///
  /// In fr, this message translates to:
  /// **'Rounds par partie'**
  String get statsRoundsPerGame;

  /// Statistics row (Cricket): fewest rounds to win.
  ///
  /// In fr, this message translates to:
  /// **'Partie la plus courte'**
  String get statsShortestGame;

  /// Statistics row (Cricket): points per game.
  ///
  /// In fr, this message translates to:
  /// **'Points par partie'**
  String get statsPointsPerGame;

  /// Statistics row (Cricket): bulls hit.
  ///
  /// In fr, this message translates to:
  /// **'Bulls'**
  String get statsBulls;

  /// Statistics row (Cricket): rounds played.
  ///
  /// In fr, this message translates to:
  /// **'Rounds joués'**
  String get statsRoundsPlayed;

  /// Statistics row (score games): average score.
  ///
  /// In fr, this message translates to:
  /// **'Score moyen'**
  String get statsAverageScore;

  /// Statistics row (score games): best score.
  ///
  /// In fr, this message translates to:
  /// **'Meilleur score'**
  String get statsBestScore;

  /// Sharing: the server cannot be reached.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez le réseau.'**
  String get shareUnreachable;

  /// Sharing: the phones run incompatible versions.
  ///
  /// In fr, this message translates to:
  /// **'Un des téléphones utilise une autre version de l’application : mettez-la à jour sur les deux.'**
  String get shareIncompatible;

  /// Sharing: dialog title.
  ///
  /// In fr, this message translates to:
  /// **'Session partagée'**
  String get shareTitle;

  /// Sharing: how to join, when only this phone enters scores.
  ///
  /// In fr, this message translates to:
  /// **'Sur l’autre téléphone : « Rejoindre une session » à l’accueil, puis ce code. Il affiche la partie.'**
  String get shareHintLocked;

  /// Sharing: how to join, when every phone can enter scores.
  ///
  /// In fr, this message translates to:
  /// **'Sur l’autre téléphone : « Rejoindre une session » à l’accueil, puis ce code. Il affiche la partie, et peut saisir lui aussi.'**
  String get shareHintOpen;

  /// Sharing: the connection dropped.
  ///
  /// In fr, this message translates to:
  /// **'Connexion perdue : elle reprend dès que le réseau revient.'**
  String get shareLost;

  /// Sharing: switch keeping score entry on this phone.
  ///
  /// In fr, this message translates to:
  /// **'Saisie sur ce téléphone seulement'**
  String get shareLockInput;

  /// Sharing: explains the input switch.
  ///
  /// In fr, this message translates to:
  /// **'Les autres téléphones ne font qu’afficher.'**
  String get shareLockInputNote;

  /// Sharing: how many devices have joined.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{1 appareil a rejoint} other{{count} appareils ont rejoint}}'**
  String shareJoined(int count);

  /// Sharing: retry button.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get shareRetry;

  /// Sharing: button taking the session off the line.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter le partage'**
  String get shareStop;

  /// Sharing: closes the dialog.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get shareClose;

  /// Join dialog: title.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre une session'**
  String get shareJoinTitle;

  /// Join dialog: where to find the code.
  ///
  /// In fr, this message translates to:
  /// **'Le code s’affiche sur le téléphone qui partage la session : l’icône de partage, en haut de la partie.'**
  String get shareJoinHint;

  /// Join dialog: label of the code field.
  ///
  /// In fr, this message translates to:
  /// **'Code'**
  String get shareCodeLabel;

  /// Join dialog: no session has this code.
  ///
  /// In fr, this message translates to:
  /// **'Aucune session partagée sous ce code.'**
  String get shareNotFound;

  /// Join dialog: confirm button.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get shareJoinButton;

  /// Keep dialog: title.
  ///
  /// In fr, this message translates to:
  /// **'Garder cette session ?'**
  String get shareKeepTitle;

  /// Keep dialog: explains what keeping does and asks who the people are.
  ///
  /// In fr, this message translates to:
  /// **'Elle s’ajoute à l’historique et aux statistiques de ce téléphone. Qui est qui ?'**
  String get shareKeepBody;

  /// Keep dialog: the person is not a known player.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau joueur'**
  String get shareKeepNewPlayer;

  /// Keep dialog: two people were matched to one player.
  ///
  /// In fr, this message translates to:
  /// **'Deux personnes ne peuvent pas être le même joueur.'**
  String get shareKeepClash;

  /// Keep dialog: keeping ends the open session.
  ///
  /// In fr, this message translates to:
  /// **'La session en cours sur ce téléphone sera terminée : elle passe dans l’historique.'**
  String get shareKeepEndsOpen;

  /// Keep dialog: dismiss button.
  ///
  /// In fr, this message translates to:
  /// **'Ne pas garder'**
  String get shareKeepNo;

  /// Keep dialog: confirm button.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get shareKeepYes;

  /// Avatar picker: title.
  ///
  /// In fr, this message translates to:
  /// **'Avatar'**
  String get avatarTitle;

  /// Avatar picker: heading of the icon choices.
  ///
  /// In fr, this message translates to:
  /// **'Icône'**
  String get avatarIconHeading;

  /// Avatar picker: heading of the colour choices.
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get avatarColorHeading;

  /// Avatar picker: confirm button.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get avatarOk;

  /// Avatar picker: tooltip of the close button.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get avatarClose;

  /// Setup: menu item opening the avatar picker.
  ///
  /// In fr, this message translates to:
  /// **'Avatar…'**
  String get avatarMenuItem;

  /// Tooltip of the button opening the avatar picker.
  ///
  /// In fr, this message translates to:
  /// **'Changer l’avatar'**
  String get avatarChange;

  /// Avatar picker: name of the dart icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Fléchette'**
  String get avatarIconDart;

  /// Avatar picker: name of the target icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Cible'**
  String get avatarIconTarget;

  /// Avatar picker: name of the bullseye icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Mouche'**
  String get avatarIconBullseye;

  /// Avatar picker: name of the crosshair icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Viseur'**
  String get avatarIconCrosshair;

  /// Avatar picker: name of the trophy icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Trophée'**
  String get avatarIconTrophy;

  /// Avatar picker: name of the medal icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Médaille'**
  String get avatarIconMedal;

  /// Avatar picker: name of the flame icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Flamme'**
  String get avatarIconFlame;

  /// Avatar picker: name of the lightning bolt icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Éclair'**
  String get avatarIconBolt;

  /// Avatar picker: name of the star icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Étoile'**
  String get avatarIconStar;

  /// Avatar picker: name of the diamond icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Diamant'**
  String get avatarIconDiamond;

  /// Avatar picker: name of the beer icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Bière'**
  String get avatarIconBeer;

  /// Avatar picker: name of the rocket icon, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Fusée'**
  String get avatarIconRocket;

  /// Avatar picker: name of the red colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Rouge'**
  String get avatarColorRed;

  /// Avatar picker: name of the pink colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Rose'**
  String get avatarColorPink;

  /// Avatar picker: name of the purple colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Violet'**
  String get avatarColorPurple;

  /// Avatar picker: name of the indigo colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Indigo'**
  String get avatarColorIndigo;

  /// Avatar picker: name of the blue colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Bleu'**
  String get avatarColorBlue;

  /// Avatar picker: name of the teal colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Sarcelle'**
  String get avatarColorTeal;

  /// Avatar picker: name of the green colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Vert'**
  String get avatarColorGreen;

  /// Avatar picker: name of the orange colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Orange'**
  String get avatarColorOrange;

  /// Avatar picker: name of the brown colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Marron'**
  String get avatarColorBrown;

  /// Avatar picker: name of the slate colour, read by screen readers.
  ///
  /// In fr, this message translates to:
  /// **'Ardoise'**
  String get avatarColorSlate;

  /// Account: title of the screen of the signed-in account, and menu entry opening it.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get accountMyTitle;

  /// Top bar: tooltip and screen-reader name of the avatar button opening the account menu.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountMenuTooltip;

  /// Home: greeting of the signed-in person.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String homeGreeting(String name);

  /// Account: notice shown after every sign-up, whatever the server answered. Must never reveal whether the address already has an account.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez le lien de l’email de confirmation, puis connectez-vous ici. Si un compte existe déjà avec cet email, vous ne recevrez rien : essayez de réinitialiser le mot de passe.'**
  String get accountSignUpNotice;

  /// Settings: entry opening the players list, and title of that screen.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs'**
  String get settingsPlayers;

  /// Players screen: bottom bar button removing the selected players.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ({count})'**
  String playersRemove(int count);

  /// Players screen: title of the confirmation before removing the selected players.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, one{Retirer ce joueur ?} other{Retirer ces {count} joueurs ?}}'**
  String playersRemoveTitle(int count);

  /// Players screen: explains what removing does, in the confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Un joueur qui n’a jamais joué est supprimé. Un joueur qui a déjà joué est archivé : ses parties restent dans l’historique et les stats, et vous pouvez le restaurer.'**
  String get playersRemoveBody;

  /// Players screen: folded section of archived players.
  ///
  /// In fr, this message translates to:
  /// **'Archivés ({count})'**
  String playersArchivedTitle(int count);

  /// Players screen: button bringing an archived player back.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer'**
  String get playersRestore;

  /// Players screen: shown under the own player, who has no checkbox.
  ///
  /// In fr, this message translates to:
  /// **'C’est vous : ne peut pas être retiré.'**
  String get playersOwnHint;

  /// Players screen: shown under an account friend, who cannot be removed from here.
  ///
  /// In fr, this message translates to:
  /// **'Ami : à retirer depuis vos amis.'**
  String get playersFriendHint;

  /// Players screen: shown when there is no active player.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur.'**
  String get playersEmpty;

  /// Account: button retrying a failed sync.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get accountSyncRetry;

  /// Account menu and screen: title of the friends screen.
  ///
  /// In fr, this message translates to:
  /// **'Amis'**
  String get friendsTitle;

  /// Friends: the account's own friend code, DART-XXXX-XXXX.
  ///
  /// In fr, this message translates to:
  /// **'Votre code : {code}'**
  String friendsYourCode(String code);

  /// Friends: tooltip of the button copying the code.
  ///
  /// In fr, this message translates to:
  /// **'Copier le code'**
  String get friendsCopyCode;

  /// Friends: snackbar after copying the code.
  ///
  /// In fr, this message translates to:
  /// **'Code copié'**
  String get friendsCodeCopied;

  /// Friends: button showing the code as a QR code.
  ///
  /// In fr, this message translates to:
  /// **'QR code'**
  String get friendsShowQr;

  /// Friends: title of the dialog with the QR code.
  ///
  /// In fr, this message translates to:
  /// **'Votre code d’ami'**
  String get friendsQrTitle;

  /// Friends: help under the QR code.
  ///
  /// In fr, this message translates to:
  /// **'Scannez-le avec l’appareil photo : le lien ouvre l’application web. Dans l’application, saisissez le code.'**
  String get friendsQrHint;

  /// Friends: button copying the link that opens the web app with the code.
  ///
  /// In fr, this message translates to:
  /// **'Copier le lien'**
  String get friendsCopyLink;

  /// Friends: snackbar after copying the link.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié'**
  String get friendsLinkCopied;

  /// Friends: button, and title of the dialog asking for a code.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un ami'**
  String get friendsAdd;

  /// Friends: label of the code field.
  ///
  /// In fr, this message translates to:
  /// **'Code d’ami'**
  String get friendsCodeLabel;

  /// Friends: button sending the request in the add dialog.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get friendsSend;

  /// Friends: heading of the requests waiting for an answer.
  ///
  /// In fr, this message translates to:
  /// **'Demandes ({count})'**
  String friendsRequestsHeading(int count);

  /// Friends: button refusing a request.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get friendsRefuse;

  /// Friends: button accepting a request.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get friendsAccept;

  /// Friends: heading of the friends list.
  ///
  /// In fr, this message translates to:
  /// **'Vos amis'**
  String get friendsListHeading;

  /// Friends: shown when there is no friend yet.
  ///
  /// In fr, this message translates to:
  /// **'Partagez votre code pour jouer avec vos amis'**
  String get friendsEmpty;

  /// Friends: menu entry drawing a new code, and title of its confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Changer de code'**
  String get friendsChangeCode;

  /// Friends: confirmation of a code change.
  ///
  /// In fr, this message translates to:
  /// **'L’ancien code ne marchera plus.'**
  String get friendsChangeCodeBody;

  /// Friends: confirm button of a code change.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get friendsChangeCodeConfirm;

  /// Friends: snackbar once the request reached the code's owner.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get friendsRequestSent;

  /// Friends: snackbar when the owner had asked first.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes maintenant amis.'**
  String get friendsNowFriends;

  /// Friends: the code is wrong or was replaced; never says whose it was.
  ///
  /// In fr, this message translates to:
  /// **'Code inconnu'**
  String get friendsCodeUnknown;

  /// Friends: the code is a friend's.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes déjà amis.'**
  String get friendsAlreadyFriends;

  /// Friends: the code entered is the account's own.
  ///
  /// In fr, this message translates to:
  /// **'C’est votre propre code.'**
  String get friendsOwnCode;

  /// Friends: ten wrong codes in an hour.
  ///
  /// In fr, this message translates to:
  /// **'Trop d’essais. Réessayez dans une heure.'**
  String get friendsRateLimited;

  /// Friends: the own player is not bound on the server yet.
  ///
  /// In fr, this message translates to:
  /// **'Votre profil n’est pas encore prêt. Synchronisez, puis réessayez.'**
  String get friendsNoOwnPlayer;

  /// Friends: menu entry ending a friendship, and its confirm button.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get friendsRemove;

  /// Friends: title of the unfriend confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Retirer {name} de vos amis ?'**
  String friendsRemoveTitle(String name);

  /// Friends: body of the unfriend confirmation.
  ///
  /// In fr, this message translates to:
  /// **'Les sessions déjà partagées restent visibles des deux côtés. Les prochaines ne seront plus partagées. {name} reste dans vos joueurs.'**
  String friendsRemoveBody(String name);

  /// Friends: error when unfriending fails.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de retirer cet ami.'**
  String get friendsRemoveFailed;

  /// Friends: the server could not be reached (load or action); the actions wait for a retry.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez le réseau, puis réessayez.'**
  String get friendsConnectionFailed;

  /// Friends: snackbar when the sync after a friends change failed.
  ///
  /// In fr, this message translates to:
  /// **'La synchronisation a échoué ; elle sera retentée.'**
  String get friendsSyncFailed;

  /// Friends: the server refused to bind the own player to the account; permanent until the next sign-in.
  ///
  /// In fr, this message translates to:
  /// **'Votre joueur n’a pas pu être lié à votre compte. Déconnectez-vous puis reconnectez-vous pour réessayer.'**
  String get friendsClaimRefused;

  /// Friends: tooltip of the menu of a friend's row.
  ///
  /// In fr, this message translates to:
  /// **'Plus d’actions pour {name}'**
  String friendsMoreActions(String name);

  /// History: tooltip of the top-bar menu.
  ///
  /// In fr, this message translates to:
  /// **'Plus d’actions sur l’historique'**
  String get historyMenuTooltip;

  /// Players screen: snackbar when removing, restoring or linking a player failed.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible. Réessayez.'**
  String get playersActionFailed;

  /// Players: row menu entry linking a local player to a friend, and title of the friend choice.
  ///
  /// In fr, this message translates to:
  /// **'Lier à un ami'**
  String get playersLink;

  /// Players: title of the dialog choosing the friend a local player is.
  ///
  /// In fr, this message translates to:
  /// **'{name} est lequel de vos amis ?'**
  String playersLinkTitle(String name);

  /// Players: help under the friend choice.
  ///
  /// In fr, this message translates to:
  /// **'Ses anciennes parties s’affichent sous l’ami, sur vos appareils. Seules les prochaines parties seront partagées avec lui.'**
  String get playersLinkBody;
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
