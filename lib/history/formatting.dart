import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../session/session.dart';

/// "sam. 03/10/2026 · 21:05" or "Sat, Oct 3, 2026 · 9:05 PM", in the
/// device's local time and in the language in use.
String sessionDate(DateTime when, AppLocalizations l10n) =>
    DateFormat(l10n.historyDatePattern, l10n.localeName).format(when.toLocal());

/// Whose a friend's session is: the friend's name, or why there is none.
String friendOwnerLabel(SessionRecord record, AppLocalizations l10n) =>
    switch (record.ownerName) {
      final name? => l10n.historyFriendSession(name),
      null when record.ownerAccount == null => l10n.historyDeletedAccount,
      null => l10n.historyFriendSessionUnknown,
    };

/// "Partie de Bob · Ana, Bob · 2 parties": a session's line in a list.
String sessionSubtitle(SessionRecord record, AppLocalizations l10n) => [
  if (record.fromFriend) friendOwnerLabel(record, l10n),
  record.state.players.map((p) => p.name).join(', '),
  l10n.historyGamesCount(record.state.games.length),
].join(' · ');

/// Whether a team played in [game].
bool hasTeam(Game game) => game.players.any((side) => side.isTeam);
