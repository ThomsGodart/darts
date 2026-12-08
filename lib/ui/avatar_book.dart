import 'package:flutter/widgets.dart';

import '../session/session.dart';
import '../theme/avatar_palette.dart';

/// The avatars of the catalog's players, by player id, for the screens that
/// meet a player without them: a journal names players by id and name
/// (docs/adr/0013), so a game on screen is dressed from here.
class AvatarBook extends ChangeNotifier {
  AvatarBook(this._catalog);

  final PlayerCatalog _catalog;
  Map<String, (String?, String?)> _stored = const {};
  bool _disposed = false;

  /// Reads the catalog again; tells listeners if an avatar changed. A
  /// catalog that cannot be read leaves the book as it was.
  Future<void> load() async {
    final Map<String, (String?, String?)> read;
    try {
      read = {
        for (final p in [
          ...await _catalog.active(),
          ...await _catalog.archived(),
        ])
          p.id: (p.avatarIcon, p.avatarColor),
      };
    } catch (_) {
      return;
    }
    if (_disposed || _sameAs(read)) return;
    _stored = read;
    notifyListeners();
  }

  bool _sameAs(Map<String, (String?, String?)> other) =>
      other.length == _stored.length &&
      other.entries.every((e) => _stored[e.key] == e.value);

  /// What to draw for [player]: what they carry, else what the catalog
  /// holds, else the default drawn from their id.
  AvatarLook lookOf(Player player) {
    final (icon, color) = _stored[player.id] ?? (null, null);
    return resolveAvatar(
      player.id,
      icon: player.avatarIcon ?? icon,
      color: player.avatarColor ?? color,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Offers the app's [AvatarBook] to the widgets below.
class AvatarBookScope extends InheritedNotifier<AvatarBook> {
  const AvatarBookScope({
    super.key,
    required AvatarBook book,
    required super.child,
  }) : super(notifier: book);

  /// The book, or null where there is none (a widget shown on its own).
  static AvatarBook? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AvatarBookScope>()?.notifier;
}

/// What to draw for [player] under [context].
AvatarLook avatarLookOf(BuildContext context, Player player) =>
    AvatarBookScope.maybeOf(context)?.lookOf(player) ??
    resolveAvatar(
      player.id,
      icon: player.avatarIcon,
      color: player.avatarColor,
    );
