// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Darts';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRename => 'Rename';

  @override
  String get homeSettingsTooltip => 'Settings';

  @override
  String get homeNewSession => 'New session';

  @override
  String get homeResume => 'Resume session';

  @override
  String get homeNothingToResume => 'No session to resume';

  @override
  String get homeResumeCheckFailed =>
      'Could not check for a session in progress.';

  @override
  String get homeHistory => 'History';

  @override
  String get homeStats => 'Statistics';

  @override
  String get homeJoin => 'Join a session';

  @override
  String get homeAbandonTitle => 'A session is in progress';

  @override
  String get homeAbandonBody =>
      'End it to start a new one? It moves to the history when the new game starts.';

  @override
  String get homeAbandonConfirm => 'End and start';

  @override
  String get homeStartGameFailed => 'Could not start the game. Try again.';

  @override
  String get homeKeepFailed => 'Could not keep the session.';

  @override
  String get setupTitleNewSession => 'New session';

  @override
  String get setupTitleNextGame => 'Next game';

  @override
  String get setupTitleNewGame => 'New game';

  @override
  String get setupPlayersTitle => 'Players';

  @override
  String get setupLoadFailed => 'Could not load the players.';

  @override
  String get setupNoPlayers => 'No players — add one below';

  @override
  String setupPlayerYou(String name) {
    return '$name (you)';
  }

  @override
  String setupPlayerOptions(String name) {
    return '$name options';
  }

  @override
  String get setupAddPlayerLabel => 'Add a player';

  @override
  String get setupAddTooltip => 'Add';

  @override
  String setupRemoveBot(String name) {
    return 'Remove $name';
  }

  @override
  String get setupVirtualOpponent => 'Virtual opponent';

  @override
  String get setupOrderTitle => 'Playing order';

  @override
  String get setupOrderHint =>
      'Drag the handle, or press and hold a row, to change the order';

  @override
  String setupMovePlayer(String name) {
    return 'Move $name';
  }

  @override
  String get setupTeamsTitle => 'Teams';

  @override
  String get setupTeamsNone => 'None';

  @override
  String setupTeamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams',
      one: '$count team',
    );
    return '$_temp0';
  }

  @override
  String setupTeamName(int number) {
    return 'Team $number';
  }

  @override
  String setupTeamSummary(int number, String name) {
    return 'Team $number: $name';
  }

  @override
  String get setupGameTitle => 'Game';

  @override
  String get setupRandom => 'Random';

  @override
  String get setupRandomTooltip =>
      'A random game and rules the chosen players can play';

  @override
  String get setupCustomScore => 'Other score…';

  @override
  String setupStartScoreValue(int score) {
    return 'Start score: $score';
  }

  @override
  String get setupDoubleIn => 'Double-in';

  @override
  String get setupDoubleInHint => 'Nothing counts before the first double';

  @override
  String get setupCheckoutRate => 'Checkout percentage';

  @override
  String get setupCheckoutRateHint => 'Asks for the darts thrown at a double';

  @override
  String get setupLegsOne => '1 leg';

  @override
  String setupLegsFirstTo(int legs) {
    return 'First to $legs';
  }

  @override
  String get setupNoSets => 'No sets';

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
  String get setupCricketBoard => 'Enter on the board';

  @override
  String get setupCricketKeypad => 'Dart keypad';

  @override
  String get setupShanghaiInstant => 'Instant Shanghai';

  @override
  String setupLives(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lives',
      one: '$count life',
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
      other: '$count holes',
      one: '$count hole',
    );
    return '$_temp0';
  }

  @override
  String get setupFinishOnBull => 'Finish on the bull';

  @override
  String setupRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds',
      one: '$count round',
    );
    return '$_temp0';
  }

  @override
  String setupPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '$count piece',
    );
    return '$_temp0';
  }

  @override
  String get setupProblemEmptyTeam => 'Each team needs at least one player';

  @override
  String get setupProblemBotCannotPlay =>
      'The virtual opponent only plays games entered as totals: X01, Count-Up, Hit and Beat, Powers of Two';

  @override
  String setupProblemTooFewPlayers(String game, int count) {
    return '$game: at least $count players';
  }

  @override
  String setupProblemTooFewTeams(String game, int count) {
    return '$game: at least $count teams';
  }

  @override
  String setupProblemTooManyPlayers(String game, int count) {
    return '$game: at most $count players';
  }

  @override
  String setupProblemTooManyTeams(String game, int count) {
    return '$game: at most $count teams';
  }

  @override
  String get setupProblemRefused => 'These rules cannot be played';

  @override
  String get setupNameEmpty => 'The name is empty';

  @override
  String get setupNameTaken => 'This name is already taken';

  @override
  String setupRemoveTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get setupRemoveBody =>
      'If they have played, they are archived: their games stay readable.';

  @override
  String get setupBotLevelTitle => 'Opponent level';

  @override
  String setupBotAverage(int average) {
    return 'Average $average';
  }

  @override
  String get setupStartScoreTitle => 'Start score';

  @override
  String get setupStartScoreHint => 'For example 1001';

  @override
  String get setupStartScoreConfirm => 'OK';

  @override
  String get setupRulesButton => 'Rules';

  @override
  String setupRulesTitle(String game) {
    return 'Rules · $game';
  }

  @override
  String get setupRulesGotIt => 'Got it';

  @override
  String get setupStart => 'Start the game';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountTitle => 'Account';

  @override
  String get settingsAccountSignIn => 'Sign in';

  @override
  String get settingsAccountSignedOutHint =>
      'History and statistics on all your devices';

  @override
  String get settingsAccountSignedInHint => 'Sync, sign out';

  @override
  String get settingsGameScreenTitle => 'Game screen';

  @override
  String get settingsPortraitLock => 'Lock to portrait';

  @override
  String get settingsPortraitLockHint =>
      'The game screen no longer turns to landscape when the phone rotates';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get settingsPrivacyTitle => 'Privacy';

  @override
  String get settingsPrivacyLoadFailed => 'Could not load the privacy policy.';

  @override
  String get welcomeIntro =>
      'Sign in to get your history and statistics on all your devices.';

  @override
  String get welcomePlayOffline => 'Play offline';

  @override
  String get welcomeOfflineNote =>
      'Everything stays on this device. You can create an account later, in the settings.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountIntro =>
      'With an account, your history and statistics follow you on all your devices. Without one, everything stays on this device.';

  @override
  String get accountModeSignIn => 'Sign in';

  @override
  String get accountModeSignUp => 'Create an account';

  @override
  String get accountSubmitSignUp => 'Create my account';

  @override
  String get accountEmailLabel => 'Email';

  @override
  String get accountEmailInvalid => 'Enter an email address.';

  @override
  String get accountPasswordLabel => 'Password';

  @override
  String get accountPasswordHelper => 'At least 8 characters';

  @override
  String get accountPasswordShow => 'Show password';

  @override
  String get accountPasswordHide => 'Hide password';

  @override
  String get accountPasswordEmpty => 'Enter a password.';

  @override
  String get accountPasswordTooShort => 'At least 8 characters.';

  @override
  String get accountForgotPassword => 'Forgot your password?';

  @override
  String get accountOr => 'or';

  @override
  String get accountGoogle => 'Continue with Google';

  @override
  String accountConfirmationSent(String email) {
    return 'A confirmation email was sent to $email. Open the link, then sign in here.';
  }

  @override
  String accountResetSent(String email) {
    return 'If an account exists for $email, a link to choose a new password has just been sent to it.';
  }

  @override
  String get accountResetTitle => 'Forgot password';

  @override
  String get accountResetHelper => 'You will get a link to choose a new one.';

  @override
  String get accountResetSend => 'Send the link';

  @override
  String get accountProblemWrongCredentials => 'Incorrect email or password.';

  @override
  String get accountProblemEmailNotConfirmed =>
      'Confirm your address first: open the link you received by email.';

  @override
  String get accountProblemEmailTaken =>
      'An account already exists for this address. Sign in.';

  @override
  String get accountProblemWeakPassword =>
      'Password too weak: at least 8 characters.';

  @override
  String get accountProblemInvalidEmail => 'Invalid email address.';

  @override
  String get accountProblemTooManyEmails =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get accountProblemNetwork => 'Could not connect. Check the network.';

  @override
  String get accountProblemServerNotReady =>
      'The accounts server is not installed yet. Try again later.';

  @override
  String get accountProblemUnknown => 'Something went wrong. Try again.';

  @override
  String get accountSignedInTitle => 'Signed in';

  @override
  String get accountOwnPlayerTitle => 'Your player';

  @override
  String get accountOwnPlayerWaiting => 'Waiting for sync…';

  @override
  String get accountOwnPlayerHint =>
      'Always in the player list, ticked for a new session.';

  @override
  String get accountSyncTitle => 'Sync';

  @override
  String get accountSyncing => 'Syncing…';

  @override
  String get accountSyncServerNotReady =>
      'The accounts server is not installed yet: nothing could be synced. Your games stay on this device.';

  @override
  String get accountSyncFailed =>
      'The last sync failed. Your games stay on this device and will go out with the next one.';

  @override
  String accountSyncedAt(String time) {
    return 'Synced at $time';
  }

  @override
  String get accountSyncedAll =>
      'History and statistics synced with your account.';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutNote =>
      'Games played signed in stay in your account and leave this device. Those played without an account stay here.';

  @override
  String get accountDelete => 'Delete my account';

  @override
  String get accountSignOutBlockedTitle => 'Sync not possible';

  @override
  String get accountSignOutBlockedBody =>
      'The latest games on this device are not in your account yet. If you sign out now, they will be lost.';

  @override
  String get accountStaySignedIn => 'Stay signed in';

  @override
  String get accountSignOutAnyway => 'Sign out anyway';

  @override
  String get accountDeleteTitle => 'Delete the account?';

  @override
  String get accountDeleteBody =>
      'Your account, and the history and statistics it keeps, will be permanently erased from our servers. This device keeps its copy.';

  @override
  String get accountNewPasswordTitle => 'New password';

  @override
  String get accountNewPasswordLater => 'Later';

  @override
  String get accountNewPasswordSave => 'Save';

  @override
  String get accountOwnNameTitle => 'Your name';

  @override
  String get accountOwnNameEmpty => 'Enter a name.';

  @override
  String get accountOwnNameTaken => 'Another player already has this name.';

  @override
  String get accountFallbackName => 'Me';
}
