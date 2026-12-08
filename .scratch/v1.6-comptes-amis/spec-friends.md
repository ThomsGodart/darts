# Spec `friends` : amis

**Status:** ready-for-agent

## Objectif

Quand un ami qui a un compte joue sur mon téléphone, la session va aussi dans son historique et ses stats (Q2, Q11 à Q15).

## Décisions

- **Ajouter** : chaque compte a un code d'ami (ex. `DART-7K3Q`), un QR et un lien de partage. L'autre entre le code ou ouvre le lien ; l'amitié existe quand il accepte. Pas de recherche par email.
- **Sur l'appareil** : un ami est un joueur lié à son compte. Il porte l'id du joueur propre de l'ami (métadonnée `player_id`), son nom et son avatar viennent de son compte.
- **Lier un joueur existant** (« Lier à un ami ») : seules les parties jouées après le lien vont à l'ami ; les anciennes restent sur l'appareil (Q12).
- **Session partagée** : le téléphone qui a enregistré la partie la possède. Ses corrections et sa suppression arrivent chez chaque ami de la partie. Un ami peut seulement la masquer de son historique et de ses stats (Q13).
- **Retirer un ami** : les parties déjà partagées restent chez lui ; les nouvelles ne le sont plus ; son joueur redevient local (Q14).
- **Vie privée** : un ami voit nom, avatar et les sessions jouées ensemble ; jamais l'email ni les autres parties (Q15).
- **Suppression du compte** (décidé le 2026-12-08) : les sessions qu'Ana a enregistrées et partagées restent lisibles par ses amis, sans propriétaire, en lecture seule ; le reste de ses données est effacé.
- Serveur : tables d'amitié et de participants, règles RLS ; conçu à l'étape 5 (ADR 0012, `RLS-POLICIES.md`).

## Critères d'acceptation

- [ ] Ana partage son code ; Bob l'entre et accepte ; chacun voit l'autre dans ses joueurs, avec nom et avatar.
- [ ] Ana joue une session avec Bob sur son téléphone ; après synchro, Bob la voit dans son historique et ses stats sur ses appareils.
- [ ] Ana supprime la session : elle disparaît chez Bob. Bob la masque : elle disparaît chez lui seulement.
- [ ] Bob ne peut ni modifier ni lire une session d'Ana où il ne joue pas (test RLS sur le serveur).
- [ ] Ana retire Bob : la session déjà partagée reste chez Bob ; la suivante ne lui arrive pas.
- [ ] Un code faux, ou remplacé par « Changer de code », donne un message clair, sans dire à qui il appartient. Le code d'ami est permanent (décidé le 2026-12-08).
