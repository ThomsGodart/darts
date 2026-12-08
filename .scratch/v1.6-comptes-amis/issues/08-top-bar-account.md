# 08: Barre du haut et Mon compte

**Status:** done
**Blocked by:** 07

- Avatar en haut à droite + menu (Mon compte, Réglages, Se déconnecter / Se connecter).
- « Bonjour {nom} » sur l'accueil (nom Google, sinon email avant le @).
- Mon compte selon DESIGN.md.
- Après inscription, toujours : « Si un compte existe déjà avec cet email, vous ne recevrez rien : essayez de réinitialiser le mot de passe. »
- Lien « Mot de passe oublié ? » sous le mot de passe, visible sans défiler à 360 × 640.
- Tests de chaque point.

## Comments

- Done. `lib/account/account_menu.dart`: `AccountMenuButton` (avatar 32 in a 48 target, `MenuAnchor`). On home it replaces the settings icon when the build has an account (the icon stays without one); `HistoryScreen` and `StatsScreen` take optional `account` (and history `settings`) and show it when given. Ticket 14 moves it into the shell.
- Sign-out confirmation shared: `signOutAsking` in `account_screen.dart`, used by the menu and Mon compte.
- Greeting: `AccountController.displayName` (own player, else Google name, else email before the @). Hidden when none is known or signed out.
- Mon compte: the "Votre joueur" section is folded into the header. The Amis row is hidden until ticket 18 (no dead row); add it above Se déconnecter then. Failed sync shows a Réessayer button, otherwise a sync icon button (same key `sync-now`).
- Sign-up: after a sign-up that does not sign in, and after `emailTaken`, the form goes back to sign-in with one neutral notice (`accountSignUpNotice`: the link-in-the-email line, then the mandated sentence). `accountConfirmationSent` (which claimed an email was sent) is removed; `accountProblemEmailTaken` stays in the mapping but sign-up never shows it.
- Forgot password is now a right-aligned button directly under the password field (sign-in mode), tested at 360 x 640 on the welcome screen and the panel.
- Tests: `test/account/account_menu_test.dart`.
