# Comptes : historique et statistiques par compte

Décision et options écartées : `docs/adr/0008-accounts-sync-whole-journals-through-supabase.md`.

## But

Créer un compte (email + mot de passe, ou Google) pour garder son historique et ses statistiques par joueur sur tous ses appareils. Le compte est facultatif : sans compte, l'application marche comme avant, hors ligne.

## Décisions (2026-12-07)

- Supabase Auth (pas better-auth : il faudrait héberger un serveur TypeScript).
- Compte facultatif.
- Un compte possède ses joueurs (moi, amis, bots) ; pas de lien entre comptes.
- Première connexion : l'historique et les joueurs locaux montent dans le compte.

## Comportement

- Réglages > Compte : se connecter, créer un compte, mot de passe oublié, Google (Android, iOS, web), se déconnecter, supprimer le compte.
- Connecté : synchronisation au démarrage, à la connexion, au passage en arrière-plan, et sur « Synchroniser maintenant ». L'écran indique la dernière synchronisation ou l'erreur.
- Un joueur créé sous le même nom sur deux appareils devient un seul joueur ; ses stats s'additionnent.
- Déconnexion : on pousse ce qui reste, puis les sessions et joueurs du compte quittent l'appareil.
- Suppression du compte : confirmation, puis le serveur efface tout ; l'appareil garde sa copie locale.

## Hors périmètre

- Lier le joueur d'un ami à son propre compte.
- Interface en anglais (ADR 0007).
- Connexion Google sur Windows, macOS et Linux.
