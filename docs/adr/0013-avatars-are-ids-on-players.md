# Avatars are ids on players

Every player, the own player, friends and local ones, has an avatar: one of 12 icons on one of 10 colours (spec-account.md, DESIGN.md "avatars").

## Decision

- **Stored as ids**, never as colour values or code points: `avatar_icon` (`dart`, `target`, `bullseye`, `crosshair`, `trophy`, `medal`, `flame`, `bolt`, `star`, `diamond`, `beer`, `rocket`) and `avatar_color` (`red`, `pink`, `purple`, `indigo`, `blue`, `teal`, `green`, `orange`, `brown`, `slate`). The palette and the icons may be retuned without touching data. Ids live in `lib/theme/avatar_palette.dart`.
- **Null means "not chosen"**: the device derives icon and colour from the player's id (a stable hash), so the default is the same on every device and survives a rename. DESIGN.md says "from the id"; spec-account.md said "from the name". The id is chosen: a name can change and two devices may spell it differently, an id cannot.
- **Columns on `players`**, local (Drift v7) and server, synced with the other player fields (`CloudPlayer.avatarIcon`, `avatarColor`). The server checks the format only (`^[a-z_]{1,32}$`); a device that meets an id it does not know draws the default.
- **Friends' avatars** are their own player's, read through `my_friends()` (ADR 0012); a friend's avatar cannot be changed on someone else's device.
- **Not in journals.** A journal names players by id and name; the avatar is looked up in the catalog (or the friend list) when drawn. A player missing from the catalog (someone in a friend's session) gets the default from their id.
- **Contrast** of white on each colour at least 3:1 in both themes, tested in `test/theme/` like `lib/theme/contrast.dart`.

## Consequences

- A player's avatar is the same wherever the catalog reaches; a friend's session shows the others with default avatars.
- Adding an icon or a colour is a code change only.
