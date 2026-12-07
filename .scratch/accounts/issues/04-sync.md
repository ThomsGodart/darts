# 04: Synchronisation

**What to build:** Pousser les lignes `dirty` et les suppressions, tirer les lignes modifiées sur le serveur. Fusion des joueurs par nom. Déclencheurs : démarrage, connexion, arrière-plan, bouton.

**Blocked by:** 01, 02, 03

**Status:** done

- [x] Tests contre un `CloudStore` en mémoire : premier import, deux appareils, conflit, suppression, fusion par nom
- [x] Déconnexion : pousser puis vider l'appareil ; échec → choix
- [x] État de la synchro sur l'écran Compte

## Comments
- 2026-12-07: agent — tested on two in-memory SQLite devices sharing an in-memory server. Known limits in ADR 0008: a session open on a device is never replaced by a pull; the same session played on two devices of one account is two sessions.
