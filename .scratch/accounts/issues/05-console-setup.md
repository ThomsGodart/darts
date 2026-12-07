# 05: Configuration des consoles (humain)

**What to build:** Ce que seul le propriétaire des comptes peut faire.

**Blocked by:** 01

**Status:** ready-for-human

- [ ] Appliquer la migration au projet Supabase (`supabase db push`)
- [ ] Google Cloud : identifiants OAuth web, Android (SHA-1 de la clé d'envoi et de Play App Signing), iOS
- [ ] Supabase > Authentication > Providers > Google : client web + secret, « Skip nonce check »
- [ ] Supabase > URL Configuration : site `https://thomsgodart.github.io/darts/`
- [ ] Builds : `--dart-define=GOOGLE_WEB_CLIENT_ID=... --dart-define=GOOGLE_IOS_CLIENT_ID=...`, URL scheme iOS inversé dans `Info.plist`
- [ ] Data safety / App Privacy : email et données de jeu liées au compte

## Comments

- 2026-12-07 : vérifié sur le projet hébergé : Google est activé, mais les tables `sessions` et `players` n'existent pas (`PGRST205`). La migration n'a pas été appliquée : la synchronisation et la suppression du compte échouent. L'app le dit maintenant (« serveur des comptes pas encore installé »).
