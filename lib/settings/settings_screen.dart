import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../account/account_controller.dart';
import '../account/account_screen.dart';
import '../l10n/l10n.dart';
import '../session/player_catalog.dart' show PlayerCatalog;
import '../theme/darts_space.dart';
import '../ui/section_title.dart';
import '../app_version.dart';
import '../session/game_config.dart' show CricketInput, GameKind, OutRule;
import '../ui/game_labels.dart' show outRuleLabel;
import 'app_settings.dart';
import 'players_screen.dart';
import 'visible_games_screen.dart';

/// The app's settings, its account, its version and its privacy policy.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    this.account,
    this.privacyAsset,
    this.catalog,
  });

  final AppSettings settings;

  /// The account the app may sign in to; no account section without it.
  final AccountController? account;

  /// The device's players; without it no Joueurs entry.
  final PlayerCatalog? catalog;

  /// The privacy text to show; by default the one in the UI's language.
  final String? privacyAsset;

  static String _privacyAssetFor(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en'
      ? 'assets/privacy_en.txt'
      : 'assets/privacy_fr.txt';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(DartsSpace.lg),
        children: [
          if (account case final account?) ...[
            SectionTitle(context.l10n.settingsAccountTitle, first: true),
            ListenableBuilder(
              listenable: account,
              builder: (context, _) => ListTile(
                key: const Key('account-tile'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(
                  account.user?.email ?? context.l10n.settingsAccountSignIn,
                ),
                subtitle: Text(
                  account.user == null
                      ? context.l10n.settingsAccountSignedOutHint
                      : context.l10n.settingsAccountSignedInHint,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AccountScreen(account: account),
                  ),
                ),
              ),
            ),
          ],
          if (catalog case final catalog?) ...[
            const SizedBox(height: DartsSpace.sectionAbove),
            ListTile(
              key: const Key('players-entry'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.group_outlined),
              title: Text(context.l10n.settingsPlayers),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlayersScreen(
                    catalog: catalog,
                    ownPlayerId: account?.ownPlayer?.id,
                  ),
                ),
              ),
            ),
          ],
          SectionTitle(
            context.l10n.settingsGameScreenTitle,
            first: account == null && catalog == null,
          ),
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) => SwitchListTile(
              key: const Key('portrait-lock'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.settingsPortraitLock),
              subtitle: Text(context.l10n.settingsPortraitLockHint),
              value: settings.portraitLock,
              onChanged: settings.setPortraitLock,
            ),
          ),
          SectionTitle(context.l10n.settingsLanguageTitle),
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) => RadioGroup<LocaleChoice>(
              groupValue: settings.locale,
              onChanged: (choice) {
                if (choice != null) settings.setLocale(choice);
              },
              child: Column(
                children: [
                  for (final (choice, label) in [
                    (LocaleChoice.system, context.l10n.settingsLanguageSystem),
                    (LocaleChoice.fr, context.l10n.settingsLanguageFrench),
                    (LocaleChoice.en, context.l10n.settingsLanguageEnglish),
                  ])
                    RadioListTile<LocaleChoice>(
                      key: Key('locale-${choice.name}'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(label),
                      value: choice,
                    ),
                ],
              ),
            ),
          ),
          SectionTitle(context.l10n.settingsThemeTitle),
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) => RadioGroup<ThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (mode) {
                if (mode != null) settings.setThemeMode(mode);
              },
              child: Column(
                children: [
                  for (final (mode, label) in [
                    (ThemeMode.dark, context.l10n.settingsThemeDark),
                    (ThemeMode.light, context.l10n.settingsThemeLight),
                    (ThemeMode.system, context.l10n.settingsThemeSystem),
                  ])
                    RadioListTile<ThemeMode>(
                      key: Key('theme-${mode.name}'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(label),
                      value: mode,
                    ),
                ],
              ),
            ),
          ),
          SectionTitle(context.l10n.settingsPlayTitle),
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) => _PlaySettings(settings: settings),
          ),
          SectionTitle(context.l10n.settingsHelpTitle),
          ListTile(
            key: const Key('report-bug'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(context.l10n.settingsReportBug),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _open(context, _bugReportUrl),
          ),
          ListTile(
            key: const Key('request-feature'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(context.l10n.settingsRequestFeature),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _open(context, _featureRequestUrl),
          ),
          ListTile(
            key: const Key('privacy-entry'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(context.l10n.settingsPrivacyTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => _PrivacyDialog(
                asset: privacyAsset ?? _privacyAssetFor(context),
              ),
            ),
          ),
          SectionTitle(context.l10n.settingsVersionTitle),
          Text(
            appVersionName,
            key: const Key('app-version'),
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  static final _bugReportUrl = Uri.parse(
    'https://github.com/ThomsGodart/darts/issues/new?labels=bug',
  );
  static final _featureRequestUrl = Uri.parse(
    'https://github.com/ThomsGodart/darts/issues/new?labels=enhancement',
  );

  /// Opens [url] in the browser, and says so when it cannot.
  static Future<void> _open(BuildContext context, Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.settingsLinkFailed('$url');
    final opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

/// The privacy policy, read from [asset], in a scrolling dialog.
class _PrivacyDialog extends StatelessWidget {
  const _PrivacyDialog({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(context.l10n.settingsPrivacyTitle),
      content: FutureBuilder<String>(
        future: rootBundle.loadString(asset),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(
              context.l10n.settingsPrivacyLoadFailed,
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            );
          }
          if (!snapshot.hasData) {
            return const SizedBox(
              height: DartsSpace.tap,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return SingleChildScrollView(
            child: Text(
              snapshot.data!,
              key: const Key('privacy-policy'),
              style: textTheme.bodyMedium,
            ),
          );
        },
      ),
      actions: [
        TextButton(
          key: const Key('privacy-close'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}

/// How games are played: entry, default rules, hints, vibration, screen,
/// confirmation and the side of the buttons.
class _PlaySettings extends StatelessWidget {
  const _PlaySettings({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          key: const Key('visible-games-entry'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsVisibleGames),
          subtitle: Text(
            l10n.settingsVisibleGamesSummary(
              settings.visibleGames.length,
              GameKind.values.length,
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => VisibleGamesScreen(settings: settings),
            ),
          ),
        ),
        _Choice<X01Entry>(
          title: l10n.settingsX01Entry,
          hint: l10n.settingsX01EntryHint,
          choiceKey: const Key('x01-entry'),
          values: {
            X01Entry.darts: l10n.boardEntryDarts,
            X01Entry.total: l10n.boardEntryTotal,
          },
          selected: settings.x01Entry,
          onChanged: settings.setX01Entry,
        ),
        _Choice<CricketInput>(
          title: l10n.settingsCricketEntry,
          choiceKey: const Key('cricket-entry'),
          values: {
            CricketInput.board: l10n.settingsCricketEntryKeyboard,
            CricketInput.keypad: l10n.boardEntryDarts,
          },
          selected: settings.cricketEntry,
          onChanged: settings.setCricketEntry,
        ),
        _Choice<int>(
          title: l10n.settingsX01Defaults,
          choiceKey: const Key('x01-start-score'),
          values: {
            for (final score in AppSettings.x01StartScores) score: '$score',
          },
          selected: settings.x01StartScore,
          onChanged: settings.setX01StartScore,
        ),
        _Choice<OutRule>(
          choiceKey: const Key('x01-out-rule'),
          values: {
            for (final rule in AppSettings.x01OutRules)
              rule: outRuleLabel(rule, l10n),
          },
          selected: settings.x01OutRule,
          onChanged: settings.setX01OutRule,
        ),
        SwitchListTile(
          key: const Key('checkout-hints'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsCheckoutHints),
          subtitle: Text(l10n.settingsCheckoutHintsHint),
          value: settings.checkoutHints,
          onChanged: settings.setCheckoutHints,
        ),
        SwitchListTile(
          key: const Key('haptic-on-throw'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsHaptic),
          value: settings.hapticOnThrow,
          onChanged: settings.setHapticOnThrow,
        ),
        SwitchListTile(
          key: const Key('keep-screen-on'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsKeepScreenOn),
          value: settings.keepScreenOn,
          onChanged: settings.setKeepScreenOn,
        ),
        SwitchListTile(
          key: const Key('confirm-game-end'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsConfirmGameEnd),
          value: settings.confirmGameEnd,
          onChanged: settings.setConfirmGameEnd,
        ),
        SwitchListTile(
          key: const Key('board-entry'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsBoardEntry),
          subtitle: Text(l10n.settingsBoardEntryHint),
          value: settings.boardEntry,
          onChanged: settings.setBoardEntry,
        ),
        _Choice<InputSide>(
          title: l10n.settingsInputSide,
          hint: l10n.settingsInputSideHint,
          choiceKey: const Key('input-side'),
          values: {
            InputSide.right: l10n.settingsInputSideRight,
            InputSide.left: l10n.settingsInputSideLeft,
          },
          selected: settings.inputSide,
          onChanged: settings.setInputSide,
        ),
      ],
    );
  }
}

/// One setting among a few values, shown as a row of segments under its
/// [title] and [hint].
class _Choice<T extends Object> extends StatelessWidget {
  const _Choice({
    required this.choiceKey,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.title,
    this.hint,
  });

  final Key choiceKey;
  final String? title;
  final String? hint;
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DartsSpace.itemGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title case final title?) Text(title, style: textTheme.bodyLarge),
          if (hint case final hint?)
            Text(
              hint,
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: DartsSpace.sm),
          SegmentedButton<T>(
            key: choiceKey,
            segments: [
              for (final entry in values.entries)
                ButtonSegment(value: entry.key, label: Text(entry.value)),
            ],
            selected: {selected},
            showSelectedIcon: false,
            onSelectionChanged: (selection) => onChanged(selection.single),
          ),
        ],
      ),
    );
  }
}
