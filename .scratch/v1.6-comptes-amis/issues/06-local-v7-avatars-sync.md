# 06: Base locale v7 et synchro des avatars

**Status:** ready-for-agent
**Blocked by:** 05

- Drift v7 selon `MIGRATIONS.md` (section v1.6) : toutes les colonnes prévues (`players` : avatar_icon, avatar_color, friend_account, linked_to ; `sessions` : owner_account, hidden, drapeau « d'un ami ») ; ajoutées aussi dans le bloc 5.
- `Player` porte l'avatar ; `CloudPlayer` et `SupabaseCloudStore` l'envoient et le reçoivent (colonnes serveur : migration du ticket 16 ; d'ici là, `InMemoryCloudStore`).
- Tests de migration depuis v1, v4, v5, v6 ; synchro d'un avatar entre deux appareils.
