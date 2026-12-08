# 19: Sessions partagées dans la synchro

**Status:** ready-for-agent
**Blocked by:** 18

- Bob reçoit les sessions d'Ana où il joue : lecture seule, jamais poussées, jamais reprises ; il peut les masquer (pour lui seul).
- Corrections et suppression d'Ana arrivent chez Bob ; une session qui n'est plus partagée disparaît, sauf celles d'un compte supprimé.
- (Fait le 2026-12-08, hors ticket : pull depuis le curseur moins une minute, `SupabaseCloudStore.pullFrom`.)
- Tests Ana/Bob de `spec-friends.md`.
