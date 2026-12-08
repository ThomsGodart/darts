import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../account/account_controller.dart';
import '../account/account_screen.dart';
import '../l10n/l10n.dart';
import '../theme/darts_space.dart';
import '../app_version.dart';
import 'app_settings.dart';

/// The app's settings, its account, its version and its privacy policy.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    this.account,
    this.privacyAsset,
  });

  final AppSettings settings;

  /// The account the app may sign in to; no account section without it.
  final AccountController? account;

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
          const SizedBox(height: DartsSpace.xl),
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
