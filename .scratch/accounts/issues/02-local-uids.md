# 02: Identifiants universels en local

**What to build:** Sessions et joueurs ont un `uid` (UUID). L'id d'un joueur dans les journaux est ce UUID. Migration 5 : UUID pour les joueurs existants, journaux réécrits. Drapeaux `dirty`, table `sync_deletions`.

**Blocked by:** None.

**Status:** ready-for-agent

- [ ] Test de migration v4 → v5 : stats du même joueur inchangées, ids réécrits (équipes comprises)
- [ ] Nouveaux joueurs et sessions : UUID
- [ ] Toute écriture marque la ligne `dirty` ; une suppression laisse une trace dans `sync_deletions`

## Comments
