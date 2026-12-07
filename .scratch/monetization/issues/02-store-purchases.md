# 02: Acheter dans Google Play et l'App Store

**What to build:** L'adaptateur de `ProStore` sur le plugin `in_app_purchase` : lire le produit `pro` et son prix local, acheter, traiter le flux `purchaseStream` (acheté, restauré, en attente, erreur, annulé), `completePurchase` (sans quoi Google rembourse au bout de 3 jours), restaurer.

**Blocked by:** 01, 04

**Status:** ready-for-agent

- [ ] Vérifier l'API actuelle du plugin dans sa documentation avant d'écrire
- [ ] Essayé avec un testeur de licence Play (piste interne) et un compte Sandbox Apple
