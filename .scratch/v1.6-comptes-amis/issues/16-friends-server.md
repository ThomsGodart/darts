# 16: Amis : serveur

**Status:** ready-for-agent
**Blocked by:** 06

- `supabase/migrations/<date>_friends.sql` depuis `draft-supabase-friends.sql` (relu, inchangé sauf correction nécessaire, notée).
- `InMemoryCloudStore` multi-comptes qui imite partages, RLS et suppression de compte, pour les tests Ana/Bob.
- Joueur propre : `claim_own_player` ; jamais changé ensuite ; une fusion par nom se fait vers lui ; l'adoption par nom ignore les amis.
- Ne pas appliquer la migration au projet (ticket 17).
