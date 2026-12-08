# v1.6 : comptes, amis, réglages, anglais : carte des modules

**Status:** waiting-for-approval

Demande du 2026-12-08 (cycle-orchestrator). Décisions prises en entretien : Q1 à Q15, résumées dans chaque spec.

## Modules

| Id | Rôle | Dépend de |
|---|---|---|
| `i18n` | L'app en français ou en anglais, selon le téléphone ou un réglage | — |
| `account` | Barre du haut avec avatar, « Bonjour {nom} », avatars icône + couleur, nom par défaut, inscription et mot de passe oublié | `i18n` |
| `players` | Liste des joueurs plus courte : amis et récents d'abord, écran « Joueurs » pour retirer et restaurer | `account` (avatars) |
| `friends` | Amis par code, QR ou lien ; une partie avec un ami va dans son historique et ses stats | `account`, `players` |
| `settings` | Nouveaux réglages, dont les jeux affichés | `i18n` |
| `flow` | Barre du bas Jouer / Historique / Stats, joueurs puis jeu, après chaque partie | `account`, `settings` |
| `stats` | Revue des stats de chaque jeu ; parties des amis dans leurs stats | `friends` |
| `ui-fit` | Rien ne sort de l'écran : tailles de téléphone, paysage, texte à 200 % | tous |

Ordre : `i18n` → `account` → `players` → `friends` ; `settings` → `flow` (peut avancer en parallèle de `friends`) → `stats` → `ui-fit`.

Specs : `spec-<id>.md` dans ce dossier.

## Commun à tous les modules

- Stack : Flutter 3.47, Dart 3.13, Drift (SQLite, worker web), Supabase (Auth, PostgREST, Realtime), `in_app_purchase` non encore ajouté.
- Commandes : `flutter analyze` ; `flutter test` ; `dart run build_runner build --delete-conflicting-outputs` après un changement de table ; `flutter build web --base-href /darts/` ; migrations serveur : `npx --yes supabase@latest db push --linked`.
- Structure : `lib/<domaine>/` (account, game, history, home, session, settings, setup, stats, storage, sync, ui) ; tests en miroir sous `test/` ; ADR dans `docs/adr/` ; données : `SCHEMA.md`, `DATA-MODEL.md`, `MIGRATIONS.md`, `RLS-POLICIES.md` ; glossaire `CONTEXT.md` ; `CHANGELOG.md`.
- Style : code en anglais, commentaires qui disent pourquoi, fichiers en CRLF, `dart format`. Tests d'écran qui trouvent les widgets par `Key` une fois l'anglais en place.
- Tests : test d'abord ; tests unitaires du domaine sans Flutter ; tests d'écran avec `pumpApp` (`test/app_test_harness.dart`) ; synchro avec `InMemoryCloudStore`. La suite reste verte à chaque commit.
- Toujours : chaque texte visible en français et en anglais ; docs mises à jour avec le code.
- Demander avant : nouvelle dépendance, migration serveur appliquée au projet, push, merge.
- Jamais : secret dans le code, nom ou marque d'une app existante, réécrire des événements passés d'un journal (sauf exceptions de l'ADR 0008).
