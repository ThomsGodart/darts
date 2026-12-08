# Darts

Une application Flutter pour compter les points aux **fléchettes** : une **session** enchaîne des parties de X01, de Cricket et de dix-sept autres jeux, sur un téléphone posé près de la cible — ou sur deux, l'un qui affiche, l'autre qui saisit.

**Version web : https://thomsgodart.github.io/darts/**

> Projet personnel. Gratuit, sans publicité. Tout fonctionne hors ligne et les scores restent sur l'appareil ; un compte est facultatif (historique sur plusieurs appareils, amis). Interface en français et en anglais.

## Sommaire

- [Ce que fait l'appli](#ce-que-fait-lappli)
- [Démarrer](#démarrer)
- [Commandes utiles](#commandes-utiles)
- [Organisation du code](#organisation-du-code)
- [Comment ça marche](#comment-ça-marche)
- [Session partagée entre téléphones](#session-partagée-entre-téléphones)
- [Version web](#version-web)
- [Tests](#tests)
- [Documentation du projet](#documentation-du-projet)
- [Limites connues](#limites-connues)
- [Licence](#licence)

## Ce que fait l'appli

### Compter

- **Dix-neuf jeux** (`GameKind`, `lib/session/game_config.dart`) : X01, Cricket, Shanghai, Killer, Halve-It, Golf, Tour de l'horloge, Bob's 27, Count-Up, Baseball, Hit and Beat, Puissances de deux, Tireuse à bière, Combat, Radar, Minigolf, Football, Warlord et Petits chevaux, dans n'importe quel ordre au fil d'une session. « Aléatoire » en tire un que les joueurs peuvent jouer ; les Réglages choisissent les jeux proposés.
- **X01** : départ à 170, 301, 501 ou 701 ; fin simple, double-out ou master-out ; double-in ; matchs en manches et en sets ; suggestions de checkout ; pourcentage de checkout.
- **Cricket** : standard ou cut-throat, saisi au clavier de fléchettes ou directement sur le tableau des marques.
- **Deux façons de saisir** : le total de la volée, ou fléchette par fléchette. Une volée saisie fléchette par fléchette reste affichée jusqu'à « Fin de tour ».
- **1 à 8 joueurs**, seuls ou en **équipes** (de tailles inégales si on veut), avec un **adversaire virtuel** au niveau choisi pour les jeux saisis au total de la volée (X01, Count-Up, Hit and Beat, Puissances de deux).
- **Annuler** revient en arrière saisie par saisie, même après la fléchette gagnante.

### Autour de la partie

- **Session reprise** depuis l'accueil : elle est enregistrée à chaque saisie.
- **Revanche** en un appui, avec l'ordre de jeu qui tourne, ou **Autre jeu** avec les mêmes joueurs.
- **Historique** des sessions, avec le détail de chacune ; il se supprime session par session ou en entier.
- **Statistiques** par joueur et par jeu, sur la période choisie.
- **Portrait ou paysage** : en paysage, le score à gauche et la saisie à droite. L'écran reste allumé pendant une partie.
- **Mode écran** : le clavier se masque, le score prend tout l'écran.

### Compte et amis (facultatifs, v1.6)

- **Compte** (email et mot de passe, ou Google sur Android, iOS et web) : l'historique, les joueurs et les statistiques suivent d'un appareil à l'autre. Seules les parties jouées connecté vont au compte (celles d'avant restent sur l'appareil) ; se déconnecter retire du téléphone celles du compte. Le compte se supprime depuis l'appli (`docs/adr/0008-accounts-sync-whole-journals-through-supabase.md`).
- **Amis** (« Mon compte > Amis ») : chaque compte a un code permanent `DART-XXXX-XXXX` (copie, QR code, lien). On ajoute un ami en tapant son code ; il accepte ; les parties jouées ensemble (l'ami est un joueur de la session, après l'amitié) arrivent dans son historique et ses stats, en lecture seule, et il peut les **masquer**. « Retirer » un ami garde les parties déjà partagées. « Lier à un ami » rattache un joueur local archivé à un ami (`docs/adr/0012-friends-read-the-sessions-they-played-in.md`).
- **Avatars** (icône et couleur par joueur), **thème** Sombre, Clair ou Système, **langue** française ou anglaise (ADR 0011), jeux affichés et saisie réglables dans les Réglages.
- **Navigation** : barre du bas Jouer, Historique, Stats ; nouvelle session en trois étapes (Joueurs, Jeu, Règles) ; après une partie, Revanche, Autre jeu ou Terminer la session (ADR 0014).
- **Le serveur des amis n'est pas encore en place.** La migration `supabase/migrations/20261215000000_friends.sql` n'est **pas appliquée** au projet Supabase hébergé (ticket 17, à la main du propriétaire) : tant qu'elle ne l'est pas, les amis, les avatars synchronisés et « Lier à un ami » répondent « serveur pas prêt ». Les comptes (première migration) sont en place.

### À deux téléphones

- Un téléphone **partage** la session et affiche un code à six chiffres ; l'autre la **rejoint** avec ce code.
- Le téléphone qui rejoint affiche la même partie, clavier masqué : c'est le tableau, posé près de la cible. Il peut saisir lui aussi, sauf si le premier se réserve la saisie.
- En quittant, il peut **garder une copie** de la session dans son propre historique, en disant qui est qui parmi ses joueurs.
- Rien n'est stocké en ligne, et sans réseau tout le reste marche comme avant.

## Démarrer

Il faut [Flutter](https://docs.flutter.dev/get-started/install) (canal stable, version 3.47 ou plus récente ; Dart 3.13).

```sh
git clone https://github.com/ThomsGodart/darts.git
cd darts
flutter pub get
flutter run
```

`flutter run` propose les appareils disponibles : téléphone Android branché, bureau Linux, Chrome.

L'appli n'a besoin d'aucune configuration. La session partagée, le compte et les amis demandent Internet ; le reste marche hors ligne.

## Commandes utiles

| Pour | Commande |
|---|---|
| Lancer les tests | `flutter test` |
| Les règles seules, en Dart pur | `flutter test test/session` |
| Vérifier le code | `flutter analyze` |
| Mettre en forme | `dart format lib test` |
| APK Android | `flutter build apk --release` |
| Site web | `flutter build web --release` |
| Régénérer le code de la base après un changement de schéma | `dart run build_runner build` |
| Essayer le partage à travers le vrai projet Supabase | `flutter test --dart-define=LIVE_SHARE=true test/share/supabase_live_test.dart` |

L'APK est écrit dans `build/app/outputs/flutter-apk/app-release.apk`. La signature et la publication sur le Play Store sont décrites dans `docs/release/android-1.0.0.md`.

## Organisation du code

```
lib/
  session/    Le domaine, en Dart pur : événements, règles des dix-neuf jeux, état, stats
  storage/    Base locale (drift / SQLite, version 7) : sessions, joueurs, réglages
  share/      Session partagée en direct : protocole, synchronisation, transport Supabase
  sync/       Synchronisation compte <-> appareil (SyncEngine, CloudStore)
  account/    Connexion, joueur propre, écrans de compte
  friends/    Code d'ami, demandes, liste d'amis (FriendsGateway)
  shell/      Barre du bas (MainShell)
  setup/      Choix des joueurs, du jeu et de ses règles
  game/       L'écran de partie : tableaux de score, claviers, adversaire virtuel
  home/       Accueil (Jouer)
  history/    Historique et détail d'une session
  stats/      Statistiques
  settings/   Réglages, joueurs, jeux affichés, version, confidentialité
  l10n/       Textes français et anglais (fichiers ARB, générés par gen-l10n)
  ui/         Libellés, règles affichées, avatars et tableaux partagés entre écrans
  theme/      Couleurs, espacements, thème clair et sombre
test/         Les tests, rangés comme lib/
web/          Page d'accueil du site, confidentialité et fichiers SQLite pour le navigateur
supabase/     Migrations Postgres (comptes, amis) et script de retour arrière
docs/         Décisions d'architecture, publication, idées
.scratch/     Spécifications et tickets, en markdown
```

Le code est en anglais, l'interface en français et en anglais. Le vocabulaire du domaine est dans `CONTEXT.md`.

## Comment ça marche

### Le journal

L'état d'une session n'est jamais stocké : c'est le résultat du **journal**, la liste ordonnée de ses événements (partie lancée, fléchette lancée, volée terminée…).

`Session` (`lib/session/session_facade.dart`) est la seule entrée du domaine : elle valide une commande, ajoute un événement au journal et en déduit le nouvel état (`fold.dart`, `state.dart`). Annuler, c'est retirer le dernier événement et recalculer. Reprendre une session, c'est relire son journal.

Les écrans ne touchent ni au domaine ni au stockage : ils passent par `SessionLauncher` et `SessionController`.

### Le stockage

Les journaux, les joueurs et les réglages sont dans une base SQLite locale, par [drift](https://drift.simonbinder.eu/). Le schéma (`schemaVersion` 7) est dans `lib/storage/app_database.dart` ; après l'avoir modifié, il faut régénérer le code et ajouter une migration avec un nouveau `schemaVersion`. Les tables, les migrations et les règles d'accès du serveur sont dans `SCHEMA.md`, `MIGRATIONS.md` et `RLS-POLICIES.md`.

### Deux choses faciles à casser

- **Les noms stockés.** Les types d'événements (`EventTypes`) et les jeux (`GameKind`) sont écrits dans la base par leur nom. En renommer un casse les journaux existants, sauf migration.
- **Les règles déjà jouées.** Le calcul de l'état doit continuer à relire les anciens journaux à l'identique. Les événements voyagent aussi entre téléphones qui partagent une session, parfois dans des versions différentes de l'appli.

## Session partagée entre téléphones

Puisqu'une session n'est que son journal, la partager revient à faire tenir le même journal par plusieurs téléphones. Ils se l'échangent par les canaux temps réel d'un projet [Supabase](https://supabase.com/), sur un canal nommé d'après le code. Le partage en direct n'utilise ni table, ni compte, ni serveur de jeu (à ne pas confondre avec les sessions partagées avec des amis, qui passent par le compte).

- Chaque changement du journal porte une version. Un téléphone envoie ce qui a changé ; celui qui a manqué une version redemande le journal entier, par exemple après une coupure de réseau.
- Deux saisies au même instant sur deux téléphones : une seule est gardée, l'autre disparaît de tous les écrans.
- La session est enregistrée par le téléphone qui partage. Il refuse qu'on lui réécrive les parties déjà jouées, et peut se réserver la saisie.
- Les téléphones doivent parler la même version du protocole (`ShareSignal.protocol`) ; sinon l'appli demande de se mettre à jour.

Conséquence assumée : le canal est public. Quelqu'un qui devinerait un code actif pourrait voir la partie et y saisir tant qu'elle est partagée. C'est acceptable pour une partie de fléchettes ; le détail est dans `docs/adr/0006-a-shared-session-is-its-journal-on-a-broadcast-line.md`.

L'adresse du projet et sa clé publique sont dans `lib/backend.dart`. Cette clé est faite pour être distribuée avec l'appli. Pour utiliser un autre projet, aucune préparation n'est nécessaire côté Supabase :

```sh
flutter run --dart-define=SUPABASE_URL=https://<ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<clé>
```

Une valeur vide donne une appli sans partage.

## Version web

Le site est publié sur GitHub Pages par `.github/workflows/pages.yml` : à chaque poussée sur `main`, le workflow lance les tests, compile le site et le déploie.

Chaque demande de fusion passe par `.github/workflows/ci.yml` : format, analyse, tests, recherche de secrets (`.gitleaks.toml`) et compilation du bundle Android.

Dans un navigateur, SQLite tourne en WebAssembly. Deux fichiers de `web/` en dépendent :

| Fichier | Vient de | Version à suivre |
|---|---|---|
| `sqlite3.wasm` | publications GitHub de `simolus3/sqlite3.dart`, étiquette `sqlite3-<version>` | celle de `sqlite3` dans `pubspec.lock` |
| `drift_worker.js` | publications GitHub de `simolus3/drift`, étiquette `drift-<version>` | celle de `drift` dans `pubspec.lock` |

Après une montée de version de l'un de ces paquets, il faut retélécharger le fichier correspondant.

Les données du site sont gardées par le navigateur, séparément de celles de l'appli Android. Un navigateur peut partager ou rejoindre une session comme un téléphone : un ordinateur ou une tablette fait un bon tableau.

## Tests

`flutter test` lance toute la suite. Elle couvre :

- **les règles** des dix-neuf jeux : busts et checkouts, marques du Cricket, vies du Killer, matchs, équipes, adversaire virtuel, avec des tests de propriétés sur les totaux possibles ;
- **le journal** : chaque événement s'écrit et se relit, y compris ceux des anciennes versions ;
- **le stockage** : les mêmes tests de contrat passent sur la base en mémoire et sur SQLite ;
- **le partage** : deux téléphones sur un réseau simulé, avec coupures, saisies simultanées, messages malformés et versions incompatibles ;
- **les écrans** : des sessions entières jouées à travers l'interface, en portrait et en paysage ; une matrice qui dessine chaque écran et chaque jeu en plusieurs tailles, tailles de texte, langues et thèmes et échoue au moindre débordement (`test/ui/overflow_matrix_test.dart`) ;
- **les comptes et les amis** : un serveur multi-comptes en mémoire (`lib/sync/in_memory_server.dart`) joue la synchronisation, les codes, les demandes et les sessions partagées avec les amis ;
- **les textes** : aucun texte visible hors des fichiers ARB (`test/l10n/no_hardcoded_text_test.dart`).

Le test du partage à travers le vrai projet Supabase n'est lancé que sur demande (voir [Commandes utiles](#commandes-utiles)). Aucun test ne parle encore au vrai serveur pour les amis : la migration n'y est pas appliquée (ticket 17) ; le SQL a été rejoué dans un Postgres en mémoire (`.scratch/v1.6-comptes-amis/friends-sql-check.mjs`).

## Documentation du projet

| Fichier | Contenu |
|---|---|
| `CONTEXT.md` | Le vocabulaire du domaine : termes du code et de l'interface. |
| `ARCHITECTURE.md`, `DESIGN.md` | Les modules et les flux ; les jetons et les écrans. |
| `SCHEMA.md`, `DATA-MODEL.md`, `MIGRATIONS.md`, `RLS-POLICIES.md` | Les données : base locale et Supabase, modèle, migrations, règles d'accès. |
| `docs/adr/` | Les décisions difficiles à défaire, avec leur raison. |
| `docs/release/` | Fiches Play Store (fr, en) et App Store, formulaire Data safety, étapes de publication Android, liste de ce qui reste à faire pour publier. |
| `CHANGELOG.md` | Ce qui change d'une version à l'autre. |
| `.scratch/<fonctionnalité>/` | Spécifications et tickets, en markdown (`docs/agents/issue-tracker.md`). |
| `CLAUDE.md` | Les consignes données à l'assistant de code qui travaille sur le projet. |

## Limites connues

- **Session partagée** : couverte par les tests automatiques et essayée entre deux clients à travers Supabase, mais pas encore éprouvée sur deux vrais téléphones pendant une soirée. La liste de ce qu'il reste à vérifier est dans `.scratch/shared-session/issues/02-device-validation.md`.
- **Amis : serveur pas encore en place.** La migration `20261215000000_friends.sql` n'est pas appliquée au projet Supabase hébergé (ticket 17) ; les chemins Supabase des amis n'ont jamais été essayés contre un vrai serveur (seulement contre le serveur en mémoire des tests et un Postgres en mémoire pour le SQL). Les points ouverts de la v1.6 sont dans `.scratch/v1.6-comptes-amis/issues/25-follow-ups.md`.
- **Pas d'identité commune entre comptes sans amitié** : hors amis, un joueur n'existe que dans le catalogue de son compte ou de son téléphone. La copie gardée par le téléphone qui rejoint une session en direct rapproche les joueurs par leur nom.
- **Amis : pas de lien d'appli ni de scanner** : le QR code et le lien ouvrent l'appli web ; sur mobile le code se tape. Le lien se copie, il n'y a pas de feuille de partage.- **Version web** : compilée et ouverte dans Chrome ; pas essayée sur d'autres navigateurs ni sur une partie entière.
- **Rapports de plantage** : le code est prêt (Crashlytics, en production seulement), mais aucun projet Firebase n'est branché.
- **iOS, macOS, Windows, Linux** : les projets existent, mais seul Android est visé.

## Licence

Aucune licence n'est attachée à ce dépôt pour l'instant : le code est consultable, mais sa réutilisation n'est pas autorisée par défaut.
