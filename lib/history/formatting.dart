import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';

/// "sam. 03/10/2026 · 21:05" or "Sat, Oct 3, 2026 · 9:05 PM", in the
/// device's local time and in the language in use.
String sessionDate(DateTime when, AppLocalizations l10n) =>
    DateFormat(l10n.historyDatePattern, l10n.localeName).format(when.toLocal());

/// Whether a team played in [game].
bool hasTeam(Game game) => game.players.any((side) => side.isTeam);
