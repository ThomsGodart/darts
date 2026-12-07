# 03: Écran Compte

**What to build:** Réglages > Compte. Connexion et création par email, Google, mot de passe oublié, déconnexion, suppression du compte. Messages d'erreur en français.

**Blocked by:** 01

**Status:** done

- [x] `AccountGateway` (interface) + implémentation Supabase + implémentation mémoire pour les tests
- [x] Tests d'écran : connexion, création (email à confirmer), erreur, déconnexion, suppression confirmée
- [x] Google masqué sur ordinateur
- [x] Web : lien de réinitialisation → saisie du nouveau mot de passe

## Comments
- 2026-12-07: agent — tested against an in-memory gateway only. The Supabase gateway and native Google sign-in are unverified until the consoles are set up (ticket 05).
