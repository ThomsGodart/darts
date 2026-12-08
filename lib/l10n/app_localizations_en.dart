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
  String get boardDartboardHint => 'Board: tap where the dart landed';

  @override
  String get boardEntryDarts => 'Darts';

  @override
  String get boardEntryTarget => 'Board';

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
  String get gameNextLeg => 'Next leg';

  @override
  String get gameRematch => 'Play again';

  @override
  String get gameNextGame => 'Next game';

  @override
  String get gameUndoCheckout => 'Undo the checkout';

  @override
  String get gameUndoLastEntry => 'Undo the last entry';

  @override
  String get gameEndSession => 'End the session';
}
