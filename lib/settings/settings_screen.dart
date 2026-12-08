import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../account/account_controller.dart';
import '../account/account_screen.dart';
import '../l10n/l10n.dart';
import '../session/player_catalog.dart' show PlayerCatalog;
import '../theme/darts_space.dart';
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
            Text(
              context.l10n.settingsAccountTitle,
              style: textTheme.titleLarge,
            ),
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
            const SizedBox(height: DartsSpace.xl),
          ],
          if (catalog case final catalog?) ...[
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
            const SizedBox(height: DartsSpace.xl),
          ],
          Text(
            context.l10n.settingsGameScreenTitle,
            style: textTheme.titleLarge,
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
          Text(context.l10n.settingsLanguageTitle, style: textTheme.titleLarge),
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
          const SizedBox(height: DartsSpace.xl),
          Text(context.l10n.settingsThemeTitle, style: textTheme.titleLarge),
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
          const SizedBox(height: DartsSpace.xl),
          Text(context.l10n.settingsPlayTitle, style: textTheme.titleLarge),
          ListenableBuilder(
            listenable: settings,
            builder: (context, _) => _PlaySettings(settings: settings),
          ),
          const SizedBox(height: DartsSpace.xl),
          Text(context.l10n.settingsVersionTitle, style: textTheme.titleLarge),
          const SizedBox(height: DartsSpace.xs),
          Text(
            appVersionName,
            key: const Key('app-version'),
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: DartsSpace.xl),
          Text(context.l10n.settingsPrivacyTitle, style: textTheme.titleLarge),
          const SizedBox(height: DartsSpace.sm),
          FutureBuilder<String>(
            future: rootBundle.loadString(
              privacyAsset ?? _privacyAssetFor(context),
            ),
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
                return const Center(child: CircularProgressIndicator());
              }
              return Text(
                snapshot.data!,
                key: const Key('privacy-policy'),
                style: textTheme.bodyMedium,
              );
            },
          ),
        ],
      ),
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
            X01Entry.total: l10n.boardEntryTotal,
            X01Entry.darts: l10n.boardEntryDarts,
          },
          selected: settings.x01Entry,
          onChanged: settings.setX01Entry,
        ),
        _Choice<CricketInput>(
          title: l10n.settingsCricketEntry,
          choiceKey: const Key('cricket-entry'),
          values: {
            CricketInput.board: l10n.boardEntryTarget,
            CricketInput.keypad: l10n.settingsCricketEntryKeypad,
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
      padding: const EdgeInsets.symmetric(vertical: DartsSpace.sm),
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
          const SizedBox(height: DartsSpace.xs),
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
