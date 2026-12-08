import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/darts_space.dart';

/// Warns that local storage stopped accepting writes.
class PersistFailureBanner extends StatelessWidget {
  const PersistFailureBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const Key('persist-failure-banner'),
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DartsSpace.lg,
          vertical: DartsSpace.md,
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
            const SizedBox(width: DartsSpace.md),
            Expanded(
              child: Text(
                context.l10n.gamePersistFailure,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
