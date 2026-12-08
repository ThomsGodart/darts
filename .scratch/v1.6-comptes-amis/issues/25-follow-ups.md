# 25: Points ouverts de la v1.6

**Status:** needs-triage
**Blocked by:** (voir chaque point)

Ce qui reste ouvert à la fin de la v1.6 (commit `cde9629`), recueilli des revues et des tickets 17 à 24. Rien ici n'est corrigé ; chaque point est à trier (ticket, décision ou abandon).

## Serveur

- [ ] **Chemins Supabase jamais essayés contre un vrai serveur.** La migration `supabase/migrations/20261215000000_friends.sql` n'est pas appliquée au projet hébergé : tout ce qui touche aux amis, aux avatars synchronisés et à « Lier à un ami » n'a été joué que contre `InMemoryServer` (`lib/sync/in_memory_server.dart`) et contre le SQL rejoué dans un Postgres en mémoire (`friends-sql-check.mjs`). Bloqué par le ticket 17 (humain) ; ensuite, jouer les 14 vérifications de `RLS-POLICIES.md` et un essai à trois comptes sur de vrais appareils.
- [ ] **Id frais pour le joueur propre quand `claim_own_player` est refusé** (suite client de l'ADR 0012, « Follow-up for the client »). Aujourd'hui un refus est permanent (`AccountController.ownPlayerClaimRefused`, remis à zéro à la déconnexion) et l'écran le dit ; la réparation (donner au joueur propre un nouvel id) demande de réécrire l'historique local (l'id est dans les journaux), ce qui touche à la règle « le journal n'est pas réécrit » (ADR 0008, MIGRATIONS.md). À décider.

## Client

- [ ] **`HomeScreen._load` : `history()` non rattrapé.** Quand la lecture échoue alors que l'accueil n'est pas construit, le futur `widget.launcher.history()` (`lib/home/home_screen.dart`, `_load`) n'a personne pour l'écouter : erreur non gérée. À rattraper (journaliser) ou à ne lancer que quand l'écran est monté.
- [ ] **Pas de « délier ».** « Lier à un ami » n'a pas d'action inverse : le lien (`players.linked_to`) ne se défait pas depuis l'appli.
- [ ] **Le lien d'ami se copie, il ne se partage pas.** Pas de feuille de partage du système (`friendsCopyLink`). Les liens d'appli (App Links, universal links) attendent le domaine personnalisé (`.scratch/infra-migration/spec.md`) ; pas de scanner de QR dans l'appli.
- [ ] **Écran des stats : invités des amis.** Le point 5 de `stats-review.md` n'est pas fait : `_peopleOf` (`lib/stats/stats_screen.dart`) peut lister, avec les sessions d'amis, des gens qui ne sont pas dans le catalogue (invités d'un ami, amis de l'ami). À limiter au catalogue (joueur propre et amis, alias `linked_to` compris).
- [ ] **Copie gardée et session d'ami : doublon encore heuristique.** La comparaison de forme et de scores qui évite de compter deux fois une session en direct gardée et la même reçue d'un ami reste approximative pour le Cricket et pour les jeux sans score final.

## Tests et captures

- [ ] **Matrice de débordement incomplète** (`test/ui/overflow_matrix_test.dart`) : pas de téléphone en paysage (360 x 640 tourné) et, parmi les dialogues, seul « Ajouter un ami » est couvert.
- [ ] **Web : « Ajouter Ajouter ».** Le bouton « Ajouter » est lu deux fois dans l'arbre sémantique du web (libellé et info-bulle, ticket 24). Pas reproduit en natif : à vérifier avec TalkBack et VoiceOver avant de corriger.
- [ ] **Format.** `dart format --output=none --set-exit-if-changed lib test` signale 10 fichiers à ce commit (`lib/account/account_menu.dart`, `lib/friends/friends_screen.dart`, `lib/home/home_screen.dart`, `lib/settings/players_screen.dart`, `lib/stats/stats_screen.dart`, `lib/theme/avatar_palette.dart`, `test/friends/friends_retry_test.dart`, `test/session/stats_fixes_test.dart`, `test/settings/visible_games_test.dart`, `test/sync/supabase_cloud_store_test.dart`) ; la CI (`.github/workflows/ci.yml`) échouerait sur cette étape. À reformater avant la fusion.

## Texte légal

- [ ] **Relire les paragraphes « Amis » de la confidentialité** (`web/privacy.html`, `assets/privacy_fr.txt`, `assets/privacy_en.txt`), la base légale et la durée de conservation de `friend_code_attempts` (pas de purge planifiée : voir `DATA-MODEL.md`). Brouillon d'assistant, pas un avis juridique.
