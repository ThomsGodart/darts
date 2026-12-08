import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';
import '../session_launcher.dart';

/// Hides a friend's session from my history and stats, with a snackbar to
/// take it back. [changed] runs after each change, so the caller reads its
/// list again. Says whether the session was hidden.
Future<bool> hideWithUndo(
  BuildContext context,
  SessionLauncher launcher,
  SessionRecord record,
  VoidCallback changed,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    await launcher.setSessionHidden(record, true);
  } catch (error) {
    debugPrint('History: session not hidden: $error');
    messenger.showSnackBar(SnackBar(content: Text(l10n.historyHideFailed)));
    return false;
  }
  changed();
  messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.historyHideConfirm),
      action: SnackBarAction(
        key: const Key('history-hide-undo'),
        label: l10n.commonCancel,
        onPressed: () async {
          try {
            await launcher.setSessionHidden(record, false);
          } catch (error) {
            debugPrint('History: session not shown again: $error');
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.historyHideFailed)),
            );
          }
          changed();
        },
      ),
    ),
  );
  return true;
}
