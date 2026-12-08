import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/player_catalog.dart' show PlayerCatalog;
import '../settings/app_settings.dart';
import '../settings/settings_screen.dart';
import '../theme/darts_space.dart';
import '../ui/player_avatar.dart';
import 'account_controller.dart';
import 'account_screen.dart';

/// The avatar in the top bar and the menu it opens: the account, the
/// settings, signing in or out. It sits in the top bar of each destination of
/// the navigation shell.
class AccountMenuButton extends StatelessWidget {
  const AccountMenuButton({
    super.key,
    required this.account,
    required this.settings,
    this.catalog,
    this.onSettingsClosed,
  });

  final AccountController account;
  final AppSettings settings;

  /// The catalog behind the Joueurs entry of the settings; no entry without it.
  final PlayerCatalog? catalog;

  /// Called once the settings screen, opened from the menu, is left.
  final VoidCallback? onSettingsClosed;

  Future<void> _openAccount(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => AccountScreen(account: account)),
  );

  Future<void> _openSettings(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          settings: settings,
          account: account,
          catalog: catalog,
        ),
      ),
    );
    onSettingsClosed?.call();
  }

  Future<void> _signOut(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await signOutAsking(context, account);
    } catch (error) {
      final text = accountProblemText(l10n, problemOf(error));
      if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: account,
    builder: (context, _) {
      final l10n = context.l10n;
      final user = account.user;
      final own = account.ownPlayer;
      return MenuAnchor(
        menuChildren: [
          if (user != null) ...[
            _MenuHeader(account: account),
            MenuItemButton(
              key: const Key('menu-my-account'),
              leadingIcon: const Icon(Icons.person_outline),
              onPressed: () => _openAccount(context),
              child: Text(l10n.accountMyTitle),
            ),
          ] else
            MenuItemButton(
              key: const Key('menu-sign-in'),
              leadingIcon: const Icon(Icons.login),
              onPressed: () => _openAccount(context),
              child: Text(l10n.settingsAccountSignIn),
            ),
          MenuItemButton(
            key: const Key('menu-settings'),
            leadingIcon: const Icon(Icons.settings_outlined),
            onPressed: () => _openSettings(context),
            child: Text(l10n.settingsTitle),
          ),
          if (user != null) ...[
            const Divider(height: 1),
            MenuItemButton(
              key: const Key('menu-sign-out'),
              leadingIcon: const Icon(Icons.logout),
              onPressed: () => _signOut(context),
              child: Text(l10n.accountSignOut),
            ),
          ],
        ],
        builder: (context, controller, _) => IconButton(
          key: const Key('account-menu'),
          tooltip: l10n.accountMenuTooltip,
          constraints: const BoxConstraints.tightFor(
            width: DartsSpace.tap,
            height: DartsSpace.tap,
          ),
          icon: user != null && own != null
              ? PlayerAvatar(player: own, size: DartsSpace.avatarMd)
              : const Icon(
                  Icons.account_circle_outlined,
                  size: DartsSpace.avatarMd,
                ),
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
        ),
      );
    },
  );
}

/// Who is signed in: avatar, name, and the email in small.
class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.account});

  final AccountController account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final own = account.ownPlayer;
    final name = account.displayName;
    final email = account.user?.email;
    return Padding(
      key: const Key('menu-header'),
      padding: const EdgeInsets.symmetric(
        horizontal: DartsSpace.md,
        vertical: DartsSpace.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: DartsSpace.menuMinWidth,
          maxWidth: DartsSpace.menuMaxWidth,
        ),
        child: Row(
          children: [
            if (own != null)
              PlayerAvatar(player: own, size: DartsSpace.avatarMd)
            else
              const Icon(
                Icons.account_circle_outlined,
                size: DartsSpace.avatarMd,
              ),
            const SizedBox(width: DartsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (name != null)
                    Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  if (email != null)
                    Text(
                      email,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
