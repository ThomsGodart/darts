import 'package:flutter/material.dart';

import '../theme/darts_space.dart';
import 'account_controller.dart';
import 'account_screen.dart';

/// The first screen while signed out: sign in or create an account, or
/// play without one.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.account,
    required this.onPlayOffline,
  });

  final AccountController account;

  /// The person chose to play without an account.
  final VoidCallback onPlayOffline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // A form across a tablet or a desktop window is hard to read.
            constraints: const BoxConstraints(maxWidth: 480),
            child: SignInPanel(
              key: const Key('welcome'),
              account: account,
              header: [
                const SizedBox(height: DartsSpace.xl),
                Text(
                  'Darts',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall,
                ),
                const SizedBox(height: DartsSpace.sm),
                Text(
                  'Connectez-vous pour retrouver votre historique et vos '
                  'statistiques sur tous vos appareils.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
              footer: [
                const SizedBox(height: DartsSpace.xl),
                const Divider(),
                const SizedBox(height: DartsSpace.md),
                OutlinedButton(
                  key: const Key('play-offline'),
                  onPressed: onPlayOffline,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(DartsSpace.tap),
                  ),
                  child: const Text('Jouer hors ligne'),
                ),
                const SizedBox(height: DartsSpace.xs),
                Text(
                  'Tout reste sur cet appareil. Vous pourrez créer un compte '
                  'plus tard, dans les réglages.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
