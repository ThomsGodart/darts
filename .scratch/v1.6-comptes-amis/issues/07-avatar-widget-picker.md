# 07: Avatar

**Status:** done
**Blocked by:** 06

- `lib/theme/avatar_palette.dart` : 10 couleurs, 12 icônes (DESIGN.md), défaut tiré de l'id ; fléchette dessinée.
- `PlayerAvatar` (24 / 32 / 72) ; choix icône + couleur (sélection visible sans la couleur seule).
- Affiché dans le choix des joueurs, le tableau des scores, l'historique.
- Tests : contraste blanc ≥ 3:1 pour chaque couleur ; défaut stable ; choix gardé.

## Comments

- Done. Palette, ids and default hash: `lib/theme/avatar_palette.dart` (hash of the code units, two multipliers for icon and colour). `PlayerAvatar` / `AvatarBadge`: `lib/ui/player_avatar.dart`; picker: `lib/ui/avatar_picker.dart` (full screen under 600 wide).
- `checkAvatarIds` is kept as a format check: ADR 0013 says a device draws the default for an id it does not know, and the contract tests store `a_b`, `x`*32. The ids live in `lib/theme` only (no Flutter import added to `lib/session`).
- `Player` equality is unchanged (still id and name). A journal carries no avatar, so `AvatarBook` (`lib/ui/avatar_book.dart`, an `InheritedNotifier` over `MaterialApp`) reads the catalog and dresses players met by id (scoreboard of a resumed game). It reloads at start, after a setup choice and whenever the account notifies (a sync). A `Player` carrying an avatar wins over the book.
- Shown in the setup list (24), the scoreboard (active 1.2 x name size, waiting 24; teams have none) and the account's own-player tile (32). The history detail lists no player names outside the stats tables, so it shows none: to do with ticket 08/stats if wanted.
- Account: a palette button beside the rename button; ticket 08 redesigns the header.
