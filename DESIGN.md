# Design

Direction: the existing look, kept. Material 3, a dark-green seed (`0xFF1B5E20`), amber for the player whose turn it is, large numbers on the scoreboard. v1.6 adds navigation, avatars and new screens in the same language; it does not restyle the game screens.

Source of truth in code: `lib/theme/app_themes.dart` (`ColorScheme.fromSeed`, light and dark), `lib/theme/darts_tokens.dart` (scoreboard colours and sizes), `lib/theme/darts_space.dart` (spacing). Components read these; no raw colour or size in a widget.

## Tokens

- **Colour:** `ColorScheme` roles (primary, surface, onSurface, error…) plus `DartsTokens` (activePlayer, bust, checkout, cricket*). Text contrast at least 4.5:1, icons and borders at least 3:1, in both themes (`lib/theme/contrast.dart` tests it).
- **Themes:** two, from the same seed (`lib/theme/app_themes.dart`). **Sombre** (dark) is the default and unchanged. **Clair** (light) is `ColorScheme.fromSeed(..., brightness: Brightness.light)` with its own `DartsTokens`: activePlayer amber `#FFB300` (black text, 11.7:1), bust `#B71C1C` (white text, 6.6:1), checkout `#1B5E20` (white text, 7.9:1), cricketMark `#212121` and cricketClosed `#1B5E20` on the light surface (15.4:1 and 7.5:1, still 13.6:1 and 6.7:1 on the active column), dead row `#E0E0E0` with `#616161` text (4.7:1). The same contrast tests run on both themes (`test/theme/app_themes_test.dart`). Setting `themeMode`: Sombre (default) / Clair / Système, applied at once; `MaterialApp` gets `theme` (light), `darkTheme` and `themeMode`.
- **Spacing:** `DartsSpace` xxs 2, xs 4, sm 8, md 12, lg 16, xl 24, xxl 32. Screen padding `lg`. Named gaps, read from tokens (v1.6.1): `sectionAbove` (xl, 24) above a section header and `sectionBelow` (sm, 8) below it, `itemGap` (sm, 8) at least between list items, buttons and segmented controls, `fieldGap` (lg, 16) between form fields and before a field's helper blocks. A section header is `SectionTitle` (`lib/ui/section_title.dart`); the first one of a page has no space above (the page padding is there). The player pick, Réglages, Mon compte, Amis, Joueurs, Jouer and the stats filters use them; `test/ui/spacing_test.dart` checks the main ones, `test/ui/overflow_matrix_test.dart` that nothing overflows at 360 × 640 and text ×2.
- **Touch:** every tappable at least `DartsSpace.tap` (48 × 48).
- **Sizes:** `DartsSpace.primaryActionHeight` 56 (main button), `avatarSm/Md/Lg/Xl` 24/32/40/72, `qrSize` 220, `skeletonHeight` 96, `cardRadius` 12, `menuMinWidth`/`menuMaxWidth` 200/280.
- **Type:** Material 3 text theme; scoreboard sizes from `DartsTokens`. No size under 12 sp. Layout must hold at 200 % text scale.
- **Shape:** Material 3 defaults (cards 12, buttons full round).
- **Motion:** Material defaults; nothing animates during a visit except the turn change. Respect reduced motion.
- **Icons:** Material Icons only, one custom painted icon (the dart). No emoji as icons.

### New: avatars (`lib/theme/avatar_palette.dart`)

A player's avatar is a filled circle in one of 10 colours with a white icon.  The icon colour is `avatarOnColor` and the QR background `qrBackground`, both named in `avatar_palette.dart`. The same 10 colours in light and dark themes; white on each is at least 3:1 (tested).

| Id | Colour | | Id | Colour |
|---|---|---|---|---|
| red | `0xFFC62828` | | teal | `0xFF00695C` |
| pink | `0xFFAD1457` | | green | `0xFF2E7D32` |
| purple | `0xFF6A1B9A` | | orange | `0xFFE65100` |
| indigo | `0xFF283593` | | brown | `0xFF4E342E` |
| blue | `0xFF1565C0` | | slate | `0xFF455A64` |

12 icons: fléchette (custom painted), cible `track_changes`, mouche `adjust`, viseur `gps_fixed`, trophée `emoji_events`, médaille `military_tech`, flamme `local_fire_department`, éclair `bolt`, étoile `star`, diamant `diamond`, bière `sports_bar`, fusée `rocket_launch`. (Material has no crown or skull: médaille and diamant replace them.)

Default: icon and colour derived from the player's id, so stable everywhere until chosen. Sizes: 24 in lists' leading slot, 32 in the top bar, 72 in the account header and picker preview. Stored by id (`avatar_icon`, `avatar_color`), never by colour value, so the palette can be retuned.

## Navigation

- `NavigationBar` at the bottom, 3 destinations: Jouer (`sports_esports` → custom dart), Historique (`history`), Stats (`bar_chart`). Hidden during a game.
- Top bar of each destination: title left, avatar right (32, in a 48 tap target). Signed out: `account_circle` outline.
- Avatar menu (`MenuAnchor`): header avatar + name + email (small); Mon compte; Réglages; divider; Se déconnecter. Signed out: Se connecter; Réglages.
- Android back: from a new-session step, back to the previous step; from a destination other than Jouer, to Jouer; from Jouer, leaves the app.

## Key screens

Wireframes at 360 × 640, French. Every screen also has the states listed under it.

### Jouer (home)

```
┌──────────────────────────────┐
│ Darts                    (A) │  (A) = avatar
│                              │
│ Bonjour Thomas               │  headlineSmall; hidden when signed out
│                              │
│ ┌──────────────────────────┐ │
│ │ Session en cours          │ │  card, only if a session is open
│ │ 501 · Ana, Bob · manche 3 │ │
│ │              [Reprendre]  │ │
│ └──────────────────────────┘ │
│                              │
│ [   + Nouvelle session     ] │  FilledButton, full width, 56 high
│                              │
│ Dernières sessions           │  up to 3, tap opens detail
│  12 déc · Cricket · Ana (T)  │  (T) = trophy icon
│                              │
├──────────────────────────────┤
│  Jouer   Historique   Stats  │
└──────────────────────────────┘
```
States: first launch (no session: only the button and one line "Vos parties apparaîtront ici"); loading (skeleton of the card); storage error (the existing persist-failure banner).

### Nouvelle session: 1. Joueurs

```
┌──────────────────────────────┐
│ ←  Joueurs           1/3     │
│ (A) Thomas (vous)        [x] │
│ Amis                         │
│ (B) Bob                  [x] │
│ (C) Chloé                [ ] │
│ Récents                      │
│ (D) Dan                  [ ] │
│ ▸ Autres joueurs (24)        │  ExpansionTile; search field inside from 8
│ [+ Ajouter un joueur]        │
│ [+ Ajouter un ami] [+ Adversaire virtuel]  │  "Ajouter un ami" only signed in and online
│ Équipes : Aucune ▾           │
│                              │
│ [        Suivant (2)       ] │  disabled with reason under it when < sides
└──────────────────────────────┘
```
Account badge: a friend and the own player carry a small `verified_user` badge on their avatar (semantic label "A un compte" / "Has an account"); local players have none. Two players may share a name (v1.6.1): the avatar and the badge tell them apart. "Ajouter un ami" opens the same dialog as the Amis screen (`showAddFriendDialog`); once the request is made, the account syncs and the list is read again, so a friend who had asked first shows at once.

States: no other player yet ("Ajoutez un joueur pour commencer"); catalog load error with Réessayer.

### Nouvelle session: 2. Jeu

```
┌──────────────────────────────┐
│ ←  Jeu               2/3     │
│ ┌──────┐ ┌──────┐ ┌──────┐   │  grid, 3 columns at 360, 4+ wider
│ │ X01  │ │Cricket│ │Killer│  │  card: game icon + name, 96 high
│ └──────┘ └──────┘ └──────┘   │
│ ┌──────┐ ┌──────┐            │  only games ticked in Réglages
│ │Golf  │ │Aléatoire│          │  Aléatoire: casino icon
│ └──────┘ └──────┘            │
└──────────────────────────────┘
```
A game the sides cannot play (Football with 3 players) is shown disabled with its reason on tap. Tap a game: step 3.

### Nouvelle session: 3. Règles

The current rules form of the chosen game, prefilled with the last choice, then the Ordre de jeu (drag handle, or hold a row; two players or more), with ⓘ Règles du jeu, and [Commencer]. The order sits here, not on step 1 (v1.6.1), so a next game of the session, which opens on step 2, reaches it too.

### After a game (bottom sheet over the result)

```
│ Ana gagne !                  │
│ [ Revanche ]                 │  FilledButton
│ [ Autre jeu ]                │  OutlinedButton → step 2, same players
│ [ Terminer la session ]      │  TextButton
```
Built as the result panel of the game screen (in place of the input pane), not as a modal sheet; same buttons, and the undo of the last entry stays under them.
En portrait, le pavé de saisie (ou ce panneau) laisse au moins 120 de hauteur au score ; s'il est plus haut que le reste (petit écran, texte à 200 %), il défile plutôt que de déborder.

### Avatar picker (dialog, full screen under 600 wide)

```
│ ✕  Avatar             [OK]   │
│          ( 72 preview )      │
│ Icône                        │
│ ◯ ◯ ◯ ◯ ◯ ◯                  │  4 × 3 grid at 360, 48 targets
│ ◯ ◯ ◯ ◯ ◯ ◯                  │
│ Couleur                      │
│ ● ● ● ● ●                    │  selected: ring + check, not colour alone
│ ● ● ● ● ●                    │
```

### Mon compte

```
│ ←  Mon compte                │
│        ( 72 avatar )  ✎      │  tap: avatar picker
│        Thomas  ✎             │  tap: rename
│        thomas@…  (small)     │
│ Synchronisé il y a 2 min  ⟳  │  or failure line with Réessayer
│ ─────────────────────────    │
│ Amis                       ▸ │
│ Se déconnecter               │
│ ─────────────────────────    │
│ Supprimer le compte          │  error colour, at the bottom
```

### Amis

```
│ ←  Amis                      │
│ Votre code : DART-7K3Q-M2XA ⧉│  copy; [QR] [Copier le lien] (no share sheet); app bar ⋮: Changer de code
│ [ Ajouter un ami ]           │  dialog: code field (no in-app scanner; the QR opens the web app)
│ Demandes (1)                 │
│ (E) Emma   [Refuser][Accepter]│
│ Vos amis                     │
│ (B) Bob                    ⋮ │  ⋮: Retirer
```
States: no friend ("Partagez votre code pour jouer avec vos amis"); offline or server unreachable ("Connexion impossible. Vérifiez le réseau, puis réessayez.", actions disabled, Réessayer); wrong or replaced code ("Code inconnu"). Codes never expire; "Changer de code" asks for confirmation ("L'ancien code ne marchera plus").

### Réglages

Grouped list: Général (Langue, Thème, Écran toujours allumé, Verrouiller en portrait); Partie (Saisie X01 : Fléchettes (défaut) puis Total ; Saisie Cricket : Clavier (défaut, touches à côté de chaque numéro) puis Fléchettes ; Règles X01 par défaut, Suggestions de sortie, Vibration, Confirmer avant de finir, Saisie sur la cible (off par défaut : propose « Cible » / « Target » dans le choix de saisie en partie), Côté des boutons); Jeux affichés ▸; Joueurs ▸; Aide (Signaler un bug, Proposer une fonctionnalité : ouvrent une nouvelle issue GitHub dans le navigateur, un message si le lien ne s’ouvre pas ; Confidentialité : la politique dans un dialogue qui défile); Version.

En partie, le choix de saisie n’apparaît que s’il propose au moins deux saisies : seule, la saisie n’affiche pas son nom.

Côté des boutons (gaucher) : seul l'écran de jeu partagé en deux (paysage, ou tablette large) change. « Gauche » met le pavé de saisie à gauche et le score à droite, « Droite » (défaut) l'inverse ; en portrait le pavé reste sous le score et rien ne bascule. Les rangées de touches ne sont pas inversées (les chiffres gardent leur ordre) ; le pavé reste d'un seul bloc, déplacé d'un côté à l'autre. Le réglage s'applique à la partie suivante ouverte, sans redémarrer.

### Joueurs (management)

List with checkboxes; selection mode shows a bottom bar [Retirer (n)]. "Archivés (n)" section folded, each with Restaurer. Own player has no checkbox.
