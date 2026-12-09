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
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeSystem => 'System';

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
  String get homeResume => 'Resume';

  @override
  String get homeResumeCardTitle => 'Session in progress';

  @override
  String get homeFirstLaunch => 'Your games will show up here';

  @override
  String get homeLastSessions => 'Latest sessions';

  @override
  String get navPlay => 'Play';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Stats';

  @override
  String get homeResumeCheckFailed =>
      'Could not check for a session in progress.';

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
  String get setupPlayersTitle => 'Players';

  @override
  String get setupStepGame => 'Game';

  @override
  String get setupStepRules => 'Rules';

  @override
  String setupStepCount(int step) {
    return '$step/3';
  }

  @override
  String setupNext(int count) {
    return 'Next ($count)';
  }

  @override
  String get setupNextNeedPlayer => 'Pick at least one player';

  @override
  String get setupLoadRetry => 'Retry';

  @override
  String get setupRandomNone => 'No shown game suits these players';

  @override
  String get setupLoadFailed => 'Could not load the players.';

  @override
  String get setupNoPlayers => 'No players — add one below';

  @override
  String get setupSectionFriends => 'Friends';

  @override
  String get setupSectionRecent => 'Recent';

  @override
  String setupSectionOthers(int count) {
    return 'Other players ($count)';
  }

  @override
  String get setupSearchLabel => 'Search a player';

  @override
  String get setupSearchNone => 'No player found';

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
  String get setupRandom => 'Random';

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
  String get setupHasAccount => 'Has an account';

  @override
  String get setupNameEmpty => 'The name is empty';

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
  String get setupRulesButton => 'Game rules';

  @override
  String setupRulesTitle(String game) {
    return 'Rules · $game';
  }

  @override
  String get setupRulesGotIt => 'Got it';

  @override
  String get setupStart => 'Start';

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
  String get settingsPlayTitle => 'Game';

  @override
  String get settingsX01Entry => 'Score entry (X01)';

  @override
  String get settingsX01EntryHint =>
      'A choice made during a game does not change this setting';

  @override
  String get settingsCricketEntry => 'Cricket entry';

  @override
  String get settingsCricketEntryKeyboard => 'Keyboard';

  @override
  String get settingsX01Defaults => 'Default X01 rules';

  @override
  String get settingsCheckoutHints => 'Checkout suggestions';

  @override
  String get settingsCheckoutHintsHint =>
      'Shows how to finish on the scoreboard';

  @override
  String get settingsHaptic => 'Vibrate on each throw';

  @override
  String get settingsKeepScreenOn => 'Keep screen on';

  @override
  String get settingsBoardEntry => 'Target entry';

  @override
  String get settingsBoardEntryHint =>
      'Adds “Target” (the drawn board) to the entry choice in a game';

  @override
  String get settingsConfirmGameEnd => 'Confirm before ending the session';

  @override
  String get settingsInputSide => 'Buttons side';

  @override
  String get settingsInputSideHint =>
      'Landscape screen: the buttons move from one side to the other';

  @override
  String get settingsInputSideRight => 'Right';

  @override
  String get settingsInputSideLeft => 'Left';

  @override
  String get settingsVisibleGames => 'Games shown';

  @override
  String settingsVisibleGamesSummary(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get settingsVisibleGamesHint =>
      'Only the ticked games are offered when choosing a game and by Random. At least one game must stay shown.';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get settingsHelpTitle => 'Help';

  @override
  String get settingsReportBug => 'Report a bug';

  @override
  String get settingsRequestFeature => 'Request a feature';

  @override
  String settingsLinkFailed(String url) {
    return 'Could not open $url';
  }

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
  String get accountPasswordHelper =>
      'At least 8 characters, with a lowercase letter, an uppercase letter, a digit and a symbol';

  @override
  String get accountPasswordShow => 'Show password';

  @override
  String get accountPasswordHide => 'Hide password';

  @override
  String get accountPasswordEmpty => 'Enter a password.';

  @override
  String get accountPasswordWeak =>
      'At least 8 characters, with a lowercase letter, an uppercase letter, a digit and a symbol.';

  @override
  String get accountForgotPassword => 'Forgot your password?';

  @override
  String get accountOr => 'or';

  @override
  String get accountGoogle => 'Continue with Google';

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
      'Password too weak: at least 8 characters, with a lowercase letter, an uppercase letter, a digit and a symbol.';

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
  String get accountOwnPlayerWaiting => 'Waiting for sync…';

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
      'Your account, and the history and statistics it keeps, will be permanently erased from our servers. This device keeps its copy. Sessions already shared with friends stay visible to them, read-only, with the names and scores you typed.';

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
  String get accountFallbackName => 'Me';

  @override
  String get commonYes => 'Yes';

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
  String get kindAroundTheClock => 'Around the Clock';

  @override
  String get kindBobs27 => 'Bob’s 27';

  @override
  String get kindCountUp => 'Count-Up';

  @override
  String get kindBaseball => 'Baseball';

  @override
  String get kindHitAndBeat => 'Hit and Beat';

  @override
  String get kindPowersOfTwo => 'Powers of Two';

  @override
  String get kindBeerTap => 'Beer Tap';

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
  String get kindHorses => 'Ludo';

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
  String get configNoInstant => 'no instant win';

  @override
  String configLives(int count) {
    return '$count lives';
  }

  @override
  String configKillerDoubles(int count) {
    return '${count}D';
  }

  @override
  String get configBull => 'bull';

  @override
  String get configMatchSetsHeading => 'Sets (legs)';

  @override
  String get configMatchLegsHeading => 'Legs';

  @override
  String gameMatchScore(String heading, String score) {
    return '$heading: $score';
  }

  @override
  String get gameSets => 'Sets';

  @override
  String get gameLegs => 'Legs';

  @override
  String get gameStatAverage => 'avg';

  @override
  String get gameStatMax => 'max';

  @override
  String get gameStatPoints => 'pts';

  @override
  String get gameStatMpr => 'MPR';

  @override
  String get gameStatNumber => 'no.';

  @override
  String get gameStatLives => 'lives';

  @override
  String get gameStatStrokes => 'strokes';

  @override
  String get gameStatTargets => 'targets';

  @override
  String get gameStatRuns => 'runs';

  @override
  String get gameStatMissed => 'missed';

  @override
  String get gameStatRemaining => 'left';

  @override
  String get gameStatCountedVisits => 'counted turns';

  @override
  String get gameStatBeers => 'beers';

  @override
  String get gameStatGlass => 'glass';

  @override
  String get gameStatSpilled => 'spilled';

  @override
  String get gameStatDamage => 'damage';

  @override
  String get gameStatHealed => 'healed';

  @override
  String get gameStatHolesSunk => 'holes sunk';

  @override
  String get gameStatGoals => 'goals';

  @override
  String get gameStatOwnGoals => 'own goals';

  @override
  String get gameStatTerritories => 'territories';

  @override
  String get gameStatForts => 'forts';

  @override
  String get gameStatConquests => 'conquests';

  @override
  String get gameStatHome => 'home';

  @override
  String get gameStatCaptures => 'captures';

  @override
  String get gameStatSessionAverage => 'session avg';

  @override
  String get gameStatSessionMpr => 'session MPR';

  @override
  String gameLengthVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '$count visit',
    );
    return '$_temp0';
  }

  @override
  String gameLengthDarts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count darts',
      one: '$count dart',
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
    return 'avg $average';
  }

  @override
  String gameSummaryDarts(int count) {
    return '$count darts';
  }

  @override
  String get gameLastVisit => 'Last visit';

  @override
  String get boardBull => 'Bull';

  @override
  String get boardMiss => 'Miss';

  @override
  String get boardMissOrZero => '0 / miss';

  @override
  String get keypadOk => 'OK';

  @override
  String get boardSingle => 'Single';

  @override
  String get boardDouble => 'Double';

  @override
  String get boardTriple => 'Treble';

  @override
  String boardSingleOf(int number) {
    return 'Single $number';
  }

  @override
  String boardDoubleOf(int number) {
    return 'Double $number';
  }

  @override
  String boardTripleOf(int number) {
    return 'Treble $number';
  }

  @override
  String get boardBullInner => 'Bull, 50';

  @override
  String get boardBullOuter => 'Outer bull, 25';

  @override
  String get boardNoMark => 'no mark';

  @override
  String boardMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '$count mark',
    );
    return '$_temp0';
  }

  @override
  String get boardClosed => 'closed';

  @override
  String boardCricketRound(int number) {
    return 'Round $number';
  }

  @override
  String get boardDartboardHint => 'Target: tap where the dart landed';

  @override
  String boardCricketMpr(String mpr) {
    return 'MPR $mpr';
  }

  @override
  String get boardEntryDarts => 'Darts';

  @override
  String get boardEntryTarget => 'Target';

  @override
  String get boardEntryTotal => 'Total';

  @override
  String boardTarget(String target) {
    return 'Target $target';
  }

  @override
  String boardHole(int current, int total) {
    return 'Hole $current / $total';
  }

  @override
  String boardRound(int current, int total) {
    return 'Round $current / $total';
  }

  @override
  String boardShanghaiNumber(int number) {
    return 'Number $number';
  }

  @override
  String get boardKillerAssign => 'Assigning numbers';

  @override
  String get boardGolfHint => 'The last dart counts: D 1 · T 3 · S 4 · miss 5';

  @override
  String boardGolfStop(String strokes) {
    return 'Stopping now: $strokes';
  }

  @override
  String boardStrokes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '$count stroke',
    );
    return '$_temp0';
  }

  @override
  String get boardHalveItHint => 'A visit with no hit halves the score';

  @override
  String get boardAroundDone => 'Clock complete';

  @override
  String get boardAroundHint => 'In order, any ring counts';

  @override
  String boardBobsHint(int score) {
    return 'Each hit: +$score · no hit: −$score';
  }

  @override
  String boardInning(int current, int total) {
    return 'Inning $current / $total';
  }

  @override
  String boardInningExtra(int number) {
    return 'Inning $number · extra innings';
  }

  @override
  String boardBaseballHint(int number) {
    return 'On $number: single 1 · double 2 · treble 3';
  }

  @override
  String get boardNewTarget => 'New target';

  @override
  String boardHitAndBeatSet(String name) {
    return '$name sets the target with their total';
  }

  @override
  String boardHitAndBeatHint(int target) {
    return 'Score $target or more, or lose a life';
  }

  @override
  String boardPowersTurn(int total) {
    return 'Turn: $total';
  }

  @override
  String get boardPowersHint =>
      'A turn counts if it makes 1, 2, 4, 8, 16, 32, 64 or 128, without going over what is left';

  @override
  String boardBeerTapHint(int glass) {
    return 'Beers · current glass. Each dart pours its score in ml, glass of $glass ml';
  }

  @override
  String get boardCombatAssign => 'Picking numbers';

  @override
  String boardCombatPick(String name) {
    return '$name picks a number';
  }

  @override
  String get boardCombatHint =>
      'Opponent’s number: −1, −2, −3 · your own: +1, +2, +3';

  @override
  String boardRadarHint(String spots) {
    return 'Targets: $spots (1, 2 and 3 damage)';
  }

  @override
  String boardMinigolfIn(String name) {
    return '$name: ball in the hole';
  }

  @override
  String boardMinigolfAim(String name, String distance, int aim) {
    return '$name: hole at $distance m, aim at $aim · treble 1 m, single 2 m, double 3 m';
  }

  @override
  String boardMinigolfPlayerIn(String name) {
    return '$name · in';
  }

  @override
  String boardMinigolfPlayerDistance(String name, String distance) {
    return '$name · $distance m';
  }

  @override
  String get boardFootballGolden => 'Overtime: next goal wins';

  @override
  String get boardFootballCenter => 'Ball in the middle';

  @override
  String boardFootballBall(int distance, String name) {
    return 'Ball $distance from $name’s goal';
  }

  @override
  String boardFootballAttack(String name, int goal) {
    return '$name · attacks the $goal';
  }

  @override
  String get boardWarlordAssign => 'Picking starts';

  @override
  String boardWarlordPick(String name) {
    return '$name picks a starting number';
  }

  @override
  String boardWarlordFort(int number) {
    return '$number (fort)';
  }

  @override
  String boardWarlordClaim(String numbers) {
    return 'To claim: $numbers';
  }

  @override
  String boardWarlordAttack(String numbers) {
    return 'To attack (treble): $numbers';
  }

  @override
  String get boardWarlordFortHint => 'Double on one of yours: fort';

  @override
  String boardHorsesDice(int first, int second) {
    return 'Dice: $first and $second';
  }

  @override
  String get boardHorsesDone => 'Dice played: end of turn';

  @override
  String boardHorsesTouchOne(int first) {
    return 'Hit the $first · a 6 brings a piece out';
  }

  @override
  String boardHorsesTouchTwo(int first, int second) {
    return 'Hit the $first or the $second · a 6 brings a piece out';
  }

  @override
  String boardHorsesSquare(int number) {
    return 'square $number';
  }

  @override
  String get gameInputUndo => 'Undo entry';

  @override
  String get gameEndVisit => 'End turn';

  @override
  String get gameBackToMenu => 'Back to menu';

  @override
  String get gameShowKeyboard => 'Show the keyboard';

  @override
  String get gameHideKeyboard => 'Hide the keyboard (screen mode)';

  @override
  String get gameShareSession => 'Share the session';

  @override
  String get gameShareOffGuest =>
      'Connection lost: the score may be out of date.';

  @override
  String get gameShareOffHost =>
      'Connection lost: the other phones are no longer following.';

  @override
  String get gameFullscreen => 'Fullscreen';

  @override
  String get gameFullscreenExit => 'Exit fullscreen';

  @override
  String get gamePersistFailure =>
      'Saving stopped — resuming may lose the next moves.';

  @override
  String gameYourTurn(String name) {
    return 'Your turn, $name!';
  }

  @override
  String get gameSharedSession => 'Shared session';

  @override
  String get gameWaitingNext => 'Waiting for the next game…';

  @override
  String get gameDeviceJoined => 'A device joined the session';

  @override
  String gameBotPlaying(String name) {
    return '$name is playing…';
  }

  @override
  String get gameCancelTitle => 'Cancel the game?';

  @override
  String get gameCancelBody =>
      'What was played in this game will be erased. You go back to choosing the players and the game.';

  @override
  String get gameCancelKeep => 'Keep playing';

  @override
  String get gameCancelConfirm => 'Cancel the game';

  @override
  String get gameEndSessionTitle => 'End the session?';

  @override
  String get gameEndSessionBody => 'It will go to the history.';

  @override
  String get gameEndSessionKeep => 'Continue';

  @override
  String get gameEndSessionConfirm => 'End';

  @override
  String gameInvalidScore(int score) {
    return 'Invalid score: $score';
  }

  @override
  String get gameFinishingMasterTitle => 'Last dart a double or a treble?';

  @override
  String get gameFinishingDoubleTitle => 'Last dart a double?';

  @override
  String get gameFinishingBody => 'Otherwise the visit is a bust.';

  @override
  String get gameFinishingNo => 'No, bust';

  @override
  String get gameDoubleDartsTitle => 'Darts at a double?';

  @override
  String get gameCheckoutDartsTitle => 'How many darts?';

  @override
  String gameThrows(String name) {
    return '$name throws';
  }

  @override
  String gameTeam(String name) {
    return 'Team $name';
  }

  @override
  String gameWinsGame(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'win',
      one: 'wins',
    );
    return '$name $_temp0!';
  }

  @override
  String gameWinsLeg(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'win',
      one: 'wins',
    );
    return '$name $_temp0 the leg';
  }

  @override
  String gameWinsMatch(String name, int members) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: 'win',
      one: 'wins',
    );
    return '$name $_temp0 the match!';
  }

  @override
  String get gameTie => 'Tie';

  @override
  String gameTieShared(String names) {
    return 'Shared win: $names';
  }

  @override
  String get gameNextLeg => 'Next leg';

  @override
  String get gameRematch => 'Rematch';

  @override
  String get gameNextGame => 'Another game';

  @override
  String get gameUndoCheckout => 'Undo the checkout';

  @override
  String get gameUndoLastEntry => 'Undo the last entry';

  @override
  String get gameEndSession => 'End the session';

  @override
  String rulesX01Start(int startScore) {
    return 'Each player starts on $startScore points. On their turn they throw 3 darts and the total is subtracted from their score.';
  }

  @override
  String get rulesX01Win => 'The first to reach exactly 0 wins.';

  @override
  String get rulesX01StraightOut => 'Any dart can finish the game.';

  @override
  String get rulesX01StraightBust =>
      'If a visit takes the score below 0, it is a bust: the visit is cancelled and the player keeps the score they had before it.';

  @override
  String get rulesX01DoubleOut =>
      'To finish, the last dart must be a double (the outer ring of the board). The bullseye counts as a double.';

  @override
  String get rulesX01DoubleOutExample =>
      'Example: 40 left, you need a double 20.';

  @override
  String get rulesX01DoubleOutBust =>
      'A visit is a bust if it takes the score below 0, leaves exactly 1 point, or reaches 0 without finishing on a double. The player then keeps the score they had before the visit.';

  @override
  String get rulesX01MasterOut =>
      'To finish, the last dart must be a double or a treble. The bullseye counts as a double.';

  @override
  String get rulesX01MasterOutExample =>
      'Example: 57 left, a treble 19 finishes the game.';

  @override
  String get rulesX01MasterOutBust =>
      'A visit is a bust if it takes the score below 0, leaves exactly 1 point, or reaches 0 on a single. The player then keeps the score they had before the visit.';

  @override
  String get rulesX01DoubleIn =>
      'Double-in: a player’s darts do not count until they have hit a double.';

  @override
  String rulesX01MatchSets(int legs, int sets) {
    return 'Match: the first to $legs legs wins the set, the first to $sets sets wins the match.';
  }

  @override
  String rulesX01MatchLegs(int legs) {
    return 'Match: the first to $legs legs wins.';
  }

  @override
  String get rulesX01LegStarter => 'The player who starts changes every leg.';

  @override
  String get rulesCricketNumbers =>
      'Only 7 numbers are played: 20, 19, 18, 17, 16, 15 and the centre of the board (the bull).';

  @override
  String get rulesCricketMarks =>
      'A dart in one of these numbers scores marks on it: 1 for a single, 2 for a double, 3 for a treble. On the bull: 1 for the outer bull, 2 for the bullseye.';

  @override
  String get rulesCricketClosed =>
      'A number is closed when a player has 3 marks on it.';

  @override
  String get rulesCricketStdScoring =>
      'Once you have closed a number, each extra mark on it scores its value in points (25 for the bull), as long as at least one opponent has not closed it.';

  @override
  String get rulesCricketStdExample =>
      'Example: you have closed 20, your opponent has not. A treble 20 scores you 60 points.';

  @override
  String get rulesCricketStdDead =>
      'A number closed by everyone scores nothing more.';

  @override
  String get rulesCricketStdWin =>
      'To win, you must have closed all 7 numbers and have at least as many points as each opponent. If you have closed everything while behind on points, you must keep scoring.';

  @override
  String get rulesCricketCutScoring =>
      'Once you have closed a number, each extra mark on it gives its value in points (25 for the bull) to each opponent who has not closed it. Points are a penalty.';

  @override
  String get rulesCricketCutExample =>
      'Example: you have closed 20, your opponent has not. A treble 20 gives them 60 points.';

  @override
  String get rulesCricketCutDead =>
      'A number closed by everyone gives nothing more.';

  @override
  String get rulesCricketCutWin =>
      'To win, you must have closed all 7 numbers and have at most as many points as each opponent. If you have closed everything while having more points than another player, you must keep giving them points.';

  @override
  String rulesShanghaiRounds(int count, int first, int last) {
    return 'The game is played over $count rounds, one per number, from $first to $last in order.';
  }

  @override
  String get rulesShanghaiDarts =>
      'Each round, everyone throws 3 darts. Only those in the round’s number count: a single is worth the number, a double 2 times the number, a treble 3 times.';

  @override
  String get rulesShanghaiExample =>
      'Example: in the round of 5, a single is worth 5 points, a double 10, a treble 15. A dart anywhere else is worth 0.';

  @override
  String get rulesShanghaiInstant =>
      'Shanghai: a player who hits a single, a double and a treble of the number in the same visit wins the game immediately.';

  @override
  String get rulesShanghaiEnd => 'After the last round, the most points wins.';

  @override
  String rulesKillerSetup(int min, int lives) {
    return 'At least $min players are needed. Each picks a number from 1 to 20 and starts with $lives lives.';
  }

  @override
  String get rulesKillerDoubles =>
      'Only doubles count: the outer ring of the board.';

  @override
  String get rulesKillerBecomeOne =>
      'To become a Killer, hit the double of your own number.';

  @override
  String rulesKillerBecomeMany(int count) {
    return 'To become a Killer, hit the double of your own number $count times.';
  }

  @override
  String get rulesKillerTakes =>
      'A Killer takes a life from an opponent each time they hit the double of that opponent’s number.';

  @override
  String get rulesKillerNotYet =>
      'Until you are a Killer, you cannot take a life from anyone.';

  @override
  String get rulesKillerSelf =>
      'Careful: a Killer who hits the double of their own number loses a life themselves.';

  @override
  String get rulesKillerEnd =>
      'At 0 lives, a player is eliminated. The last one alive wins.';

  @override
  String rulesHalveItStart(int score) {
    return 'Everyone starts on $score.';
  }

  @override
  String rulesHalveItRounds(int count) {
    return 'There are $count rounds, each with its own target, in this order: 20, 16, double 7, 14, treble 10, 17, then the bull.';
  }

  @override
  String get rulesHalveItDarts =>
      'Each round, everyone throws 3 darts at the target. Each dart that hits it adds its value to the score.';

  @override
  String get rulesHalveItValues =>
      'On 20, 16, 14 and 17, the whole number counts: a double 20 is worth 40. On “double 7”, only the double counts (14 points); on “treble 10”, only the treble (30 points). On the bull: 25 for the outer bull, 50 for the bullseye.';

  @override
  String get rulesHalveItHalve =>
      'If none of the 3 darts hits the target, the player’s score is halved, rounded up: 45 becomes 23.';

  @override
  String get rulesHalveItEnd => 'After the bull, the most points wins.';

  @override
  String rulesGolfHoles(int holes) {
    return '$holes holes are played. Hole 1 is played on number 1, hole 2 on number 2, and so on.';
  }

  @override
  String get rulesGolfDarts =>
      'At each hole, a player has up to 3 darts. They may stop after any of them: only the last one thrown counts, even if it is worse than the previous ones.';

  @override
  String rulesGolfStrokes(int miss) {
    return 'The last dart gives the number of strokes: in the double of the number, 1 stroke; in the treble, 3 strokes; in a single, 4 strokes; missing the number, $miss strokes.';
  }

  @override
  String get rulesGolfEnd => 'After the last hole, the fewest strokes wins.';

  @override
  String get rulesClockOrder =>
      'You must hit the numbers 1, 2, 3… up to 20, in order.';

  @override
  String get rulesClockOrderBull =>
      'You must hit the numbers 1, 2, 3… up to 20, in order, then the bull.';

  @override
  String get rulesClockAim =>
      'You aim at the same number until you hit it. Single, double or treble, it makes no difference: one dart in it clears the number.';

  @override
  String get rulesClockNext =>
      'As soon as a number is hit, you aim at the next one, even in the middle of your visit of 3 darts.';

  @override
  String get rulesClockWin => 'The first to get to the end wins straight away.';

  @override
  String rulesBobsStart(int score) {
    return 'Everyone starts on $score points.';
  }

  @override
  String rulesBobsRounds(int count) {
    return 'There are $count rounds: double 1, double 2… up to double 20, then the bullseye. Each round, everyone throws 3 darts at that round’s double.';
  }

  @override
  String get rulesBobsHit =>
      'Each dart in the double adds its value. Example on double 6: one dart in gives 12 points, two give 24.';

  @override
  String get rulesBobsMiss =>
      'If none of the 3 darts is in, the value of the double is subtracted once: 12 points less on double 6.';

  @override
  String get rulesBobsBull =>
      'On the bullseye, each dart in gives 50 points; none, 50 points less.';

  @override
  String get rulesBobsOut => 'A player who falls to 0 or below is eliminated.';

  @override
  String get rulesBobsEnd =>
      'After the bull, the highest score wins. If everyone is eliminated before then, the last one eliminated wins.';

  @override
  String get rulesCountUpStart => 'Everyone starts on 0.';

  @override
  String rulesCountUpRounds(int rounds) {
    return '$rounds rounds are played. Each round, everyone throws 3 darts and adds their total to their score.';
  }

  @override
  String get rulesCountUpValue =>
      'Each dart is worth what it hits: a treble 20 is worth 60, the outer bull 25, the bullseye 50.';

  @override
  String get rulesCountUpEnd => 'After the last round, the highest total wins.';

  @override
  String rulesBaseballInnings(int count) {
    return '$count innings are played. Inning 1 is played on number 1, inning 2 on number 2, and so on.';
  }

  @override
  String get rulesBaseballRuns =>
      'Each inning, everyone throws 3 darts. In the inning’s number, a single scores 1 point (a “run”), a double 2, a treble 3. A dart anywhere else scores nothing.';

  @override
  String rulesBaseballEnd(int count) {
    return 'After inning $count, the most runs wins.';
  }

  @override
  String rulesBaseballTie(int last) {
    return 'If there is a tie for the lead, one more inning is played on the next number (10, then 11…) until someone is ahead, $last at the latest.';
  }

  @override
  String rulesHitBeatLives(int lives) {
    return 'At least 2 players are needed. Each starts with $lives lives.';
  }

  @override
  String get rulesHitBeatFirst =>
      'The first player throws 3 darts: their total becomes the target.';

  @override
  String get rulesHitBeatNext =>
      'The next player must score at least as much. If they do, their total becomes the new target for the player after.';

  @override
  String get rulesHitBeatFail =>
      'If they score less, they lose a life, and the next player sets a new target with their own total.';

  @override
  String get rulesHitBeatExample =>
      'Example: Ana scores 45, so Bob needs 45 or more. He scores 60: Carla needs 60 or more.';

  @override
  String get rulesHitBeatEnd =>
      'A player with no lives left is eliminated. The last player who still has lives wins.';

  @override
  String rulesPowersStart(int start) {
    return 'Each player starts on $start and must come down to exactly 0.';
  }

  @override
  String get rulesPowersTotal =>
      'On their turn they throw 3 darts. The total is only subtracted if it is a power of two: 1, 2, 4, 8, 16, 32, 64 or 128.';

  @override
  String get rulesPowersExample =>
      'Example: 32 is subtracted, 30 does not count.';

  @override
  String get rulesPowersTooBig =>
      'A total larger than what remains does not count either.';

  @override
  String get rulesPowersWin => 'The first to reach exactly 0 wins.';

  @override
  String rulesBeerPour(int glass) {
    return 'Each dart pours its score in millilitres into a $glass ml glass: a treble 20 pours 60 ml, the bullseye 50 ml.';
  }

  @override
  String rulesBeerFull(int glass) {
    return 'When the glass reaches $glass ml, that is one beer, and you start an empty glass.';
  }

  @override
  String get rulesBeerSpill =>
      'Anything over the rim is spilled: it does not carry over to the next glass. Example: at 480 ml, a treble 20 gives a beer and spills 40 ml.';

  @override
  String rulesBeerRounds(int rounds) {
    return '$rounds rounds of 3 darts are played.';
  }

  @override
  String get rulesBeerEnd =>
      'After the last round, the most beers wins. In a tie, the fullest glass wins.';

  @override
  String rulesCombatSetup(int lives) {
    return 'At least 2 players are needed. Each picks a number from 1 to 20, different from the others, and starts with $lives lives.';
  }

  @override
  String get rulesCombatHit =>
      'Hitting an opponent’s number takes lives from them: 1 for a single, 2 for a double, 3 for a treble.';

  @override
  String rulesCombatHeal(int lives) {
    return 'Hitting your own number gives back as many lives, up to $lives. A number nobody chose does nothing.';
  }

  @override
  String get rulesCombatExample =>
      'Example: Ana has 20, Bob has 19. Ana hits a double 19: Bob loses 2 lives. Bob hits a single 19: he gets 1 back.';

  @override
  String get rulesCombatEnd =>
      'A player with no lives left is eliminated and their number no longer counts. The last one standing wins, from the very dart that eliminates the second-to-last player.';

  @override
  String get rulesRadarTargets =>
      'Each round, the radar picks three targets, the same for everyone: a single, a double and a treble, on three different numbers.';

  @override
  String get rulesRadarDamage =>
      'Each dart in a target does damage: 1 for the single, 2 for the double, 3 for the treble. Anywhere else, nothing. Example: if the radar shows 7, D12 and T3, a treble 3 does 3 damage, a single 12 none.';

  @override
  String get rulesRadarRepeat =>
      'The same target can be hit several times in the round.';

  @override
  String rulesRadarRandom(int rounds) {
    return 'The targets change every round, drawn at random when the game starts. $rounds rounds of 3 darts are played.';
  }

  @override
  String get rulesRadarEnd =>
      'After the last round, the most damage wins. In a tie, the first in playing order wins.';

  @override
  String rulesMinigolfCourse(int holes) {
    return 'The course has $holes holes. Each ball starts from the tee; the screen tells you how far the hole is and which number to aim at.';
  }

  @override
  String get rulesMinigolfDirection =>
      'Each dart is a stroke. The number hit gives the direction, like a compass: 20 is up, 6 is right, 3 is down, 11 is left.';

  @override
  String get rulesMinigolfLength =>
      'The ring gives the length: treble 1 m, single 2 m, double 3 m. A ball that stops within 50 cm of the hole drops in.';

  @override
  String get rulesMinigolfExample =>
      'Example: the hole is 4 m up. A double 20 (3 m) then a treble 20 (1 m) sink the ball; a double 20 then a single 20 take it 1 m too far.';

  @override
  String get rulesMinigolfPutt =>
      'The bull (25 or 50) is a putt: it sinks the ball if it is within 2 m of the hole, otherwise the ball does not move. A missed dart counts as a stroke.';

  @override
  String get rulesMinigolfTurns =>
      'Each player plays the hole in turn, one visit at a time, until everyone has finished. A visit stopped before 3 darts still counts 3 strokes, unless the ball is sunk.';

  @override
  String rulesMinigolfMax(int visits, int max) {
    return 'After $visits visits on a hole, a ball not sunk counts $max strokes.';
  }

  @override
  String get rulesMinigolfEnd =>
      'After the last hole, the fewest strokes wins. In a tie, the first in playing order wins.';

  @override
  String rulesFootballPitch(int goal) {
    return 'Two players or two teams. The ball starts at the centre of the pitch, $goal squares from each goal.';
  }

  @override
  String get rulesFootballDirection =>
      'The first side attacks towards the top of the board (the 20), the second towards the bottom (the 3).';

  @override
  String get rulesFootballZones =>
      'A dart in the upper half (14, 9, 12, 5, 20, 1, 18, 4, 13) pushes the ball up; in the lower half (10, 15, 2, 17, 3, 19, 7, 16, 8), down. The 6 and the 11 do not move it.';

  @override
  String get rulesFootballPush =>
      'A single pushes it one square, a double two, a treble three. The bull pushes it towards the goal you are attacking: 1 square for the 25, 2 for the 50.';

  @override
  String get rulesFootballGoal =>
      'A ball that reaches a goal scores for the side attacking that goal, even if pushed by the opponent (an own goal). It then returns to the centre.';

  @override
  String get rulesFootballExample =>
      'Example: the first side hits treble 20 then treble 5: the ball moves 6 squares, it is a goal.';

  @override
  String rulesFootballEnd(int rounds) {
    return 'After $rounds rounds, the most goals wins. If it is level, play continues: the next goal wins.';
  }

  @override
  String get rulesWarlordStart =>
      'At least 2 players are needed. Each first picks a starting number, their first territory.';

  @override
  String get rulesWarlordNeighbours =>
      'The neighbours of a number are the two numbers next to it on the board: 20 sits between 5 and 1.';

  @override
  String get rulesWarlordClaim =>
      'Any dart on a free number that neighbours one of your territories takes it.';

  @override
  String get rulesWarlordFortify =>
      'A double on one of your territories fortifies it.';

  @override
  String get rulesWarlordAttack =>
      'A treble on an opponent’s territory that neighbours one of yours takes it. If it is fortified, a first treble breaks the fortification, a second takes it.';

  @override
  String get rulesWarlordNothing =>
      'Any other throw does nothing, the bull included. Example: Ana holds 20. A single 1 gives her 1, then a single 18 gives her 18. A 6 does nothing: it neighbours none of her territories.';

  @override
  String get rulesWarlordOut => 'A player with no territory is eliminated.';

  @override
  String rulesWarlordEnd(int majority, int rounds) {
    return 'You win at once with $majority territories, or by being the last one left. Otherwise, after $rounds rounds, the most territories wins, then the most fortifications, then the first in playing order.';
  }

  @override
  String rulesHorsesSetup(int pieces) {
    return '2 to 4 players, with $pieces pieces each, all in the stable at the start.';
  }

  @override
  String rulesHorsesTrack(int track) {
    return 'The track goes around the board in $track squares; each player starts from a different place.';
  }

  @override
  String get rulesHorsesDice =>
      'Each visit, the screen rolls two dice. A dart on a number equal to a die plays that die; single, double or treble, it is the same. Each die can only be played once.';

  @override
  String get rulesHorsesSix =>
      'A 6 brings a piece out of the stable if any are left. Otherwise, the die moves your most advanced piece forward by that many squares. With no piece on the track, any other die does nothing.';

  @override
  String get rulesHorsesHome =>
      'A piece that goes past the last square is home.';

  @override
  String get rulesHorsesCapture =>
      'A piece that stops on an opponent’s square sends it back to its stable.';

  @override
  String get rulesHorsesExample =>
      'Example: the dice show 6 and 3. A single 6 brings a piece out, then a treble 3 moves it forward 3 squares. A 5 does nothing.';

  @override
  String rulesHorsesEnd(int pieces) {
    return 'The first to bring all $pieces pieces home wins.';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyEmpty => 'No sessions yet';

  @override
  String get historyLoadError => 'Could not load the history.';

  @override
  String get historyClearAll => 'Clear everything';

  @override
  String get historyTeamGames => 'With team games';

  @override
  String historyGamesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '$count game',
    );
    return '$_temp0';
  }

  @override
  String get historyDeleteTitle => 'Delete this session?';

  @override
  String historyDeleteBody(String when, String games) {
    return '$when · $games. Its games will be erased for good.';
  }

  @override
  String get historyClearTitle => 'Clear everything?';

  @override
  String historyClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count sessions in the history and their statistics',
      one: 'The session in the history and its statistics',
    );
    return '$_temp0 will be erased for good. The players and the current session stay.';
  }

  @override
  String get historyDeleteFailed => 'Could not delete.';

  @override
  String get historyDatePattern => 'EEE, MMM d, y · h:mm a';

  @override
  String get historyDetailDeleteTooltip => 'Delete the session';

  @override
  String get historyDetailDeleteBody => 'Its games will be erased for good.';

  @override
  String get historyDetailDeleteFailed => 'Could not delete this session.';

  @override
  String get historySessionStats => 'Session stats';

  @override
  String historyGameTitle(int number, String config) {
    return 'Game $number · $config';
  }

  @override
  String get historyTeamGame => 'Team game';

  @override
  String historyWinner(String name) {
    return 'Winner: $name';
  }

  @override
  String historyWinners(String name) {
    return 'Winners: $name';
  }

  @override
  String historyFriendSession(String name) {
    return '$name’s session';
  }

  @override
  String get historyFriendSessionUnknown => 'A friend’s session';

  @override
  String get historyDeletedAccount => 'Deleted account';

  @override
  String get historyHide => 'Hide';

  @override
  String get historyHideConfirm => 'Session hidden.';

  @override
  String get historyHideFailed => 'Could not hide this session.';

  @override
  String historyHiddenSessions(int count) {
    return 'Hidden sessions ($count)';
  }

  @override
  String get historyShow => 'Show';

  @override
  String get historyUnfinished => 'Not finished';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsChoosePlayers => 'Choose players';

  @override
  String get statsLoadError => 'Could not load the statistics.';

  @override
  String get statsEmpty => 'No games played yet';

  @override
  String get statsPeriodAll => 'All time';

  @override
  String get statsPeriodDay => '24 h';

  @override
  String get statsPeriodWeek => '7 d';

  @override
  String get statsPeriodMonth => '30 d';

  @override
  String get statsParticipationAll => 'All';

  @override
  String get statsParticipationSolo => 'Solo';

  @override
  String get statsParticipationTeam => 'Team';

  @override
  String get statsStartScoreAll => 'All';

  @override
  String get statsNoGames => 'No games for this choice';

  @override
  String get statsPlayersTitle => 'Players shown';

  @override
  String get statsUncheckAll => 'Uncheck all';

  @override
  String get statsCheckAll => 'Check all';

  @override
  String get statsConfirm => 'Done';

  @override
  String statsPercent(int value) {
    return '$value%';
  }

  @override
  String get statsGamesPlayed => 'Games finished';

  @override
  String get statsWins => 'Wins';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsFirstNine => 'First 9 average';

  @override
  String get statsBestVisit => 'Best visit';

  @override
  String get statsCheckout => 'Checkout';

  @override
  String get statsBestCheckout => 'Best checkout';

  @override
  String get statsShortestLeg => 'Shortest leg';

  @override
  String statsDartsValue(int count) {
    return '$count darts';
  }

  @override
  String get statsDartsPerLeg => 'Darts per leg won';

  @override
  String get statsDartsThrown => 'Darts thrown';

  @override
  String get statsMatchesPlayed => 'Matches played';

  @override
  String get statsMatchesWon => 'Matches won';

  @override
  String get statsBestRound => 'Best round';

  @override
  String statsMarksValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks',
      one: '$count mark',
    );
    return '$_temp0';
  }

  @override
  String get statsFiveMarks => '5+ marks';

  @override
  String get statsSevenMarks => '7+ marks';

  @override
  String get statsNineMarks => '9 marks';

  @override
  String get statsRoundsPerGame => 'Rounds per game';

  @override
  String get statsShortestGame => 'Shortest game';

  @override
  String get statsPointsPerGame => 'Points per game';

  @override
  String get statsBulls => 'Bulls';

  @override
  String get statsRoundsPlayed => 'Rounds played';

  @override
  String get statsAverageScore => 'Average score';

  @override
  String get statsBestScore => 'Best score';

  @override
  String get shareUnreachable => 'Could not connect. Check the network.';

  @override
  String get shareIncompatible =>
      'One of the phones runs a different version of the app: update it on both.';

  @override
  String get shareTitle => 'Shared session';

  @override
  String get shareHintLocked =>
      'On the other phone: “Join a session” on the home screen, then this code. It shows the game.';

  @override
  String get shareHintOpen =>
      'On the other phone: “Join a session” on the home screen, then this code. It shows the game, and can enter scores too.';

  @override
  String get shareLost =>
      'Connection lost: it resumes as soon as the network is back.';

  @override
  String get shareLockInput => 'Input on this phone only';

  @override
  String get shareLockInputNote => 'The other phones only display.';

  @override
  String shareJoined(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices have joined',
      one: '1 device has joined',
    );
    return '$_temp0';
  }

  @override
  String get shareRetry => 'Retry';

  @override
  String get shareStop => 'Stop sharing';

  @override
  String get shareClose => 'Close';

  @override
  String get shareJoinTitle => 'Join a session';

  @override
  String get shareJoinHint =>
      'The code is shown on the phone sharing the session: the share icon, at the top of the game.';

  @override
  String get shareCodeLabel => 'Code';

  @override
  String get shareNotFound => 'No shared session under this code.';

  @override
  String get shareJoinButton => 'Join';

  @override
  String get shareKeepTitle => 'Keep this session?';

  @override
  String get shareKeepBody =>
      'It is added to the history and statistics of this phone. Who is who?';

  @override
  String get shareKeepNewPlayer => 'New player';

  @override
  String get shareKeepClash => 'Two people cannot be the same player.';

  @override
  String get shareKeepEndsOpen =>
      'The current session on this phone will be ended: it goes into the history.';

  @override
  String get shareKeepNo => 'Do not keep';

  @override
  String get shareKeepYes => 'Keep';

  @override
  String get avatarTitle => 'Avatar';

  @override
  String get avatarIconHeading => 'Icon';

  @override
  String get avatarColorHeading => 'Colour';

  @override
  String get avatarOk => 'OK';

  @override
  String get avatarClose => 'Close';

  @override
  String get avatarMenuItem => 'Avatar…';

  @override
  String get avatarChange => 'Change avatar';

  @override
  String get avatarIconDart => 'Dart';

  @override
  String get avatarIconTarget => 'Target';

  @override
  String get avatarIconBullseye => 'Bullseye';

  @override
  String get avatarIconCrosshair => 'Crosshair';

  @override
  String get avatarIconTrophy => 'Trophy';

  @override
  String get avatarIconMedal => 'Medal';

  @override
  String get avatarIconFlame => 'Flame';

  @override
  String get avatarIconBolt => 'Lightning bolt';

  @override
  String get avatarIconStar => 'Star';

  @override
  String get avatarIconDiamond => 'Diamond';

  @override
  String get avatarIconBeer => 'Beer';

  @override
  String get avatarIconRocket => 'Rocket';

  @override
  String get avatarColorRed => 'Red';

  @override
  String get avatarColorPink => 'Pink';

  @override
  String get avatarColorPurple => 'Purple';

  @override
  String get avatarColorIndigo => 'Indigo';

  @override
  String get avatarColorBlue => 'Blue';

  @override
  String get avatarColorTeal => 'Teal';

  @override
  String get avatarColorGreen => 'Green';

  @override
  String get avatarColorOrange => 'Orange';

  @override
  String get avatarColorBrown => 'Brown';

  @override
  String get avatarColorSlate => 'Slate';

  @override
  String get accountMyTitle => 'My account';

  @override
  String get accountMenuTooltip => 'Account';

  @override
  String homeGreeting(String name) {
    return 'Hello $name';
  }

  @override
  String get accountSignUpNotice =>
      'Open the link in the confirmation email, then sign in here. If an account already exists with this email, you won\'t receive anything: try resetting your password.';

  @override
  String get settingsPlayers => 'Players';

  @override
  String playersRemove(int count) {
    return 'Remove ($count)';
  }

  @override
  String playersRemoveTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove these $count players?',
      one: 'Remove this player?',
    );
    return '$_temp0';
  }

  @override
  String get playersRemoveBody =>
      'A player who never played is deleted. A player who has played is archived: their games stay in the history and the stats, and you can restore them.';

  @override
  String playersArchivedTitle(int count) {
    return 'Archived ($count)';
  }

  @override
  String get playersRestore => 'Restore';

  @override
  String get playersOwnHint => 'That is you: cannot be removed.';

  @override
  String get playersFriendHint => 'Friend: remove them from your friends.';

  @override
  String get playersEmpty => 'No players.';

  @override
  String get accountSyncRetry => 'Retry';

  @override
  String get friendsTitle => 'Friends';

  @override
  String friendsYourCode(String code) {
    return 'Your code: $code';
  }

  @override
  String get friendsCopyCode => 'Copy code';

  @override
  String get friendsCodeCopied => 'Code copied';

  @override
  String get friendsShowQr => 'QR code';

  @override
  String get friendsQrTitle => 'Your friend code';

  @override
  String get friendsQrHint =>
      'Scan it with the camera: the link opens the web app. In the app, type the code.';

  @override
  String get friendsCopyLink => 'Copy link';

  @override
  String get friendsLinkCopied => 'Link copied';

  @override
  String get friendsAdd => 'Add a friend';

  @override
  String get friendsCodeLabel => 'Friend code';

  @override
  String get friendsSend => 'Send request';

  @override
  String friendsRequestsHeading(int count) {
    return 'Requests ($count)';
  }

  @override
  String get friendsRefuse => 'Decline';

  @override
  String get friendsAccept => 'Accept';

  @override
  String get friendsListHeading => 'Your friends';

  @override
  String get friendsEmpty => 'Share your code to play with your friends';

  @override
  String get friendsChangeCode => 'Change code';

  @override
  String get friendsChangeCodeBody => 'The old code will stop working.';

  @override
  String get friendsChangeCodeConfirm => 'Change';

  @override
  String get friendsRequestSent => 'Request sent';

  @override
  String get friendsNowFriends => 'You are now friends.';

  @override
  String get friendsCodeUnknown => 'Unknown code';

  @override
  String get friendsAlreadyFriends => 'You are already friends.';

  @override
  String get friendsOwnCode => 'That is your own code.';

  @override
  String get friendsRateLimited => 'Too many attempts. Try again in an hour.';

  @override
  String get friendsNoOwnPlayer =>
      'Your profile is not ready yet. Sync, then try again.';

  @override
  String get friendsRemove => 'Remove';

  @override
  String friendsRemoveTitle(String name) {
    return 'Remove $name from your friends?';
  }

  @override
  String friendsRemoveBody(String name) {
    return 'Sessions already shared stay visible on both sides. Later ones will not be shared. $name stays among your players.';
  }

  @override
  String get friendsRemoveFailed => 'Could not remove this friend.';

  @override
  String get friendsConnectionFailed =>
      'Could not connect. Check your network, then try again.';

  @override
  String get friendsSyncFailed => 'Sync failed; it will be tried again.';

  @override
  String get friendsClaimRefused =>
      'Your player could not be linked to your account. Sign out and back in to try again.';

  @override
  String friendsMoreActions(String name) {
    return 'More actions for $name';
  }

  @override
  String get historyMenuTooltip => 'More history actions';

  @override
  String get playersActionFailed => 'Could not do that. Try again.';

  @override
  String get playersLink => 'Link to a friend';

  @override
  String playersLinkTitle(String name) {
    return 'Which friend is $name?';
  }

  @override
  String get playersLinkBody =>
      'Their past games show under the friend, on your devices. Only later games will be shared with them.';
}
