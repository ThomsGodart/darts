# Migration : GitHub → GitLab, Supabase → VPS OVH, préprod puis prod

**Status:** needs-triage

Demande du 2026-12-07. Plan, pas encore commencé. `example.com` désigne le domaine à choisir.

## Stratégie

Héberger Supabase soi-même sur le VPS (le `docker/` officiel de `supabase/supabase`), pas le remplacer : même Auth, même API Postgres (PostgREST) et même Realtime. L'app ne change que d'adresse et de clé ; migrations et règles RLS passent telles quelles. Réécrire le serveur (Postgres nu + API maison) obligerait à refaire connexion, Google, synchro et partage.

Contrepartie : correctifs de sécurité, sauvegardes et disponibilité deviennent notre affaire.

## 1. Code vers GitLab

1. Créer le projet GitLab : New project → Import → GitHub (garde historique, issues, PR), ou `git remote add gitlab <url>` puis `git push gitlab --mirror` (historique seul).
2. Protéger `main` (merge requests seulement) et les tags `v*`.
3. Remplacer `.github/workflows/ci.yml` et `pages.yml` par un `.gitlab-ci.yml` :
   - `test` : `flutter analyze`, `flutter test` (image `ghcr.io/cirruslabs/flutter:3.47.6`) ;
   - `build` : `flutter build web --base-href / --dart-define=...`, `appbundle` Android ;
   - `deploy_preprod` : automatique sur `main` ;
   - `deploy_prod` : sur tag `v*`, lancé à la main (`when: manual`), environnement protégé.
4. Variables CI/CD masquées et protégées, par environnement (`preprod`, `production`) : `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`, `ACCOUNT_LINKS_URL`, `SSH_PRIVATE_KEY`, `DB_URL`, keystore Android en base64.
5. iOS : il faut un runner macOS, payant chez GitLab. Sinon : build sur le Mac, ou Codemagic.
6. GitLab au vert : archiver le dépôt GitHub.

## 2. VPS OVH

1. Taille : environ 4 Go de RAM pour la pile Supabase complète. Recommandé : deux VPS (petit préprod, plus gros prod) pour qu'une erreur en préprod ne touche pas la prod. Option économique : un VPS de 8 Go, deux piles séparées.
2. Ubuntu 24.04 LTS.
3. Durcissement : utilisateur non-root, SSH par clé uniquement (mot de passe désactivé), `ufw` (22, 80, 443 seulement), `fail2ban`, `unattended-upgrades`.
4. Docker Engine et le plugin compose.
5. Sauvegardes automatiques ou snapshots OVH activés.

## 3. Nom de domaine (DNS OVH)

| Nom | Vers | Rôle |
|---|---|---|
| `app.example.com` | VPS prod | app web |
| `api.example.com` | VPS prod | Supabase |
| `preprod.example.com` | VPS préprod | app web |
| `api-preprod.example.com` | VPS préprod | Supabase |

Enregistrements A (et AAAA en IPv6). TTL à 300 s avant la bascule.

## 4. Supabase sur chaque VPS

1. Copier `docker/` de `supabase/supabase` dans `/opt/supabase-<env>`.
2. Remplir `.env` :
   - secrets neufs : `POSTGRES_PASSWORD`, `JWT_SECRET`, puis `ANON_KEY` et `SERVICE_ROLE_KEY` signés avec ce secret ;
   - adresses : `API_EXTERNAL_URL=https://api.example.com`, `SITE_URL=https://app.example.com/`, `ADDITIONAL_REDIRECT_URLS` avec les adresses de l'app ;
   - email : un vrai SMTP (email OVH, Brevo ou Postmark), sinon aucun email de confirmation ne part ;
   - Google : `GOTRUE_EXTERNAL_GOOGLE_ENABLED`, `CLIENT_ID`, `SECRET`, `REDIRECT_URI=https://api.example.com/auth/v1/callback` ;
   - connexions anonymes désactivées, mot de passe de 8 caractères au moins.
3. Caddy en reverse proxy (HTTPS automatique) : `api.example.com` → `kong:8000` ; `app.example.com` → `/srv/darts/prod/current`.
4. **Jamais Postgres (5432) ni Studio exposés publiquement** : tunnel SSH (`ssh -L 5432:localhost:5432`), ou Studio derrière une authentification.
5. Migrations : `supabase db push --db-url "$DB_URL"`, depuis la CI, par le tunnel.

## 5. Données de Supabase cloud

1. `supabase db dump --linked -f schema.sql`, puis `--data-only -f data.sql`.
2. Comptes : `pg_dump` du schéma `auth` (`auth.users`, `auth.identities`). Les empreintes de mot de passe et l'id du joueur du compte (métadonnées) suivent ; le secret JWT change, donc tout le monde se reconnecte.
3. Restaurer en prod avec `psql`, vérifier les comptes de lignes, se connecter avec un compte de test.

## 6. Changements dans l'app (ticket à ouvrir)

- `lib/backend.dart` : retirer l'URL et la clé Supabase codées en dur ; chaque build les reçoit par `--dart-define`.
- `accountLinksUrl` par défaut à `https://app.example.com/` ; build web en `--base-href /` (plus de `/darts/`).
- Google Cloud : nouvelle URI de callback, nouvelles origines JavaScript ; un client OAuth pour la préprod, un pour la prod.
- Liens Android (App Links), s'ils visent GitHub Pages.

## 7. Livraison

1. Merge request : les tests tournent.
2. Merge dans `main` : sauvegarde de la base préprod, migrations poussées en préprod, build web copié sur `preprod.example.com`. On teste là.
3. Tag `vX.Y.Z` : build, puis bouton « deploy prod » : `pg_dump` de la prod, `supabase db push`, rsync du web vers `/srv/darts/prod/releases/<sha>`, bascule du lien `current`. Bundle Android en piste interne de Play, puis production.
4. Retour arrière web : `current` vers la version précédente. Les migrations ne vont qu'en avant : pour en défaire une, une nouvelle migration, ou la restauration de la sauvegarde prise juste avant.

## 8. Sauvegardes et surveillance

- `pg_dump` chaque nuit, envoyé par `restic` vers l'Object Storage OVH (S3) ; garder 7 quotidiennes, 4 hebdomadaires, 6 mensuelles. **Tester une restauration chaque mois.**
- Uptime Kuma ou healthchecks.io sur `https://api.example.com/auth/v1/health` et sur l'app web ; alerte d'espace disque.
- Images Supabase mises à jour chaque mois, en préprod d'abord.

## 9. Bascule

1. Préprod complète de bout en bout : inscription, email de confirmation, Google, synchro, partage.
2. Fenêtre annoncée, export final, import en prod.
3. Versions de l'app avec la nouvelle adresse publiées.
4. **Garder le projet Supabase cloud quelques semaines** : les téléphones restés sur une ancienne version lui parlent encore. Le supprimer quand plus personne n'utilise ces versions.
