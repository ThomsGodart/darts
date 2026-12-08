# Plan v1.6

**Status:** waiting-for-approval

Specs : `map.md`, `spec-*.md`. Décisions : ADR 0011 à 0014, `DESIGN.md`, données (`SCHEMA.md`, `DATA-MODEL.md`, `MIGRATIONS.md`, `RLS-POLICIES.md`), SQL `draft-supabase-friends.sql`. Un ticket par fichier dans `issues/`.

Chaque ticket : test d'abord, `flutter analyze` propre, `flutter test` vert, docs mises à jour, textes en français et en anglais (dès 01).

## Ordre et parallélisme

| # | Ticket | Dépend de | En parallèle avec |
|---|---|---|---|
| 01 | Fondation i18n : gen-l10n, réglage Langue, tests de clés | — | — |
| 02 | Textes : accueil, choix des joueurs, réglages, compte | 01 | 03, 04 |
| 03 | Textes : écrans de jeu, tableaux, libellés de jeux | 01 | 02, 04 |
| 04 | Textes : règles, historique, stats, partage | 01 | 02, 03 |
| 05 | Plus aucun texte en dur ; fiches stores et page vie privée | 02, 03, 04 | — |
| **✓** | **Point d'étape 1** : l'app entière en anglais | | |
| 06 | Base locale v7 (toutes les colonnes de v1.6) et synchro des avatars | 05 | 09 |
| 07 | Avatar : widget, choix icône et couleur, affiché partout | 06 | 09 |
| 08 | Barre du haut, menu avatar, « Bonjour », Mon compte, inscription, mot de passe oublié | 07 | 09 |
| 09 | Réglages : thème Clair, Sombre par défaut | 05 | 06, 07, 08 |
| 10 | Réglages : saisies, règles X01, suggestions, vibration, confirmation, côté, écran allumé | 09 | 11 |
| 11 | Réglages : jeux affichés | 09 | 10 |
| **✓** | **Point d'étape 2** : compte et réglages | | |
| 12 | Joueurs : soi, amis, récents d'abord ; autres repliés ; recherche | 08 | 14 |
| 13 | Écran Joueurs : retirer plusieurs, archivés, restaurer | 12 | 14 |
| 14 | Parcours : barre du bas, écran Jouer | 08, 11 | 12, 13 |
| 15 | Parcours : nouvelle session en 3 étapes, après une partie | 14, 12 | — |
| **✓** | **Point d'étape 3** : nouveau parcours | | |
| 16 | Amis, serveur : migration depuis le brouillon, cloud en mémoire multi-comptes, joueur propre fixé | 06 | — |
| 17 | (humain) Appliquer la migration, lancer les 11 vérifications RLS | 16 | 18 |
| 18 | Amis : code, demandes, écran Amis, QR | 16 | — |
| 19 | Amis : sessions partagées dans la synchro (lecture seule, masquer), curseur moins une minute | 18 | — |
| 20 | Amis : lier un joueur, retirer un ami, suppression du compte | 19 | — |
| **✓** | **Point d'étape 4** : Ana et Bob de bout en bout | | |
| 21 | Stats : revue écrite jeu par jeu | 05 | 06 à 20 |
| 22 | Stats : corrections de la revue, sessions d'amis comptées, masquées exclues | 21, 19 | — |
| 23 | Rien ne sort de l'écran : tests de débordement, corrections | 15, 20 | — |
| 24 | Captures du web par Playwright, relecture | 23 | — |
| **✓** | **Point d'étape 5** : vérification (étapes 10 à 13 du cycle) | | |

## Risques

- 02 à 04 touchent tous les tests d'écran (recherche par texte) : tests passés aux `Key` dans le même ticket.
- 06 : la v7 ajoute aussi ses colonnes dans le bloc 5 (il lit toutes les colonnes) ; test depuis v1, v4, v5, v6.
- 16 : la clé serveur de `players` devient `(owner_id, id)` ; aucune version avec comptes n'est publiée, donc sans risque pour des utilisateurs.
- 19 : une session reçue d'un ami ne doit jamais être poussée ni reprise ; test dédié.

## Fondation (étape 7 du cycle)

Déjà en place : tests, lint (`flutter_lints`), CI (`.github/workflows/ci.yml`), docs. Manque : l'i18n (ticket 01). Pas de hook pre-commit aujourd'hui ; non ajouté sans demande.
