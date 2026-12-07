# 01: Savoir si l'appareil a Pro

**What to build:** Une interface `ProStore` (est-ce que Pro est acquis, flux des changements, acheter, restaurer) avec une version en mémoire pour les tests. L'état acquis est gardé dans les réglages, pour s'ouvrir hors ligne sans attendre le store. Un `ProController` (ChangeNotifier) que l'app passe aux écrans, comme `AccountController`.

**Blocked by:** —

**Status:** ready-for-agent

- [ ] Tests : acheté, restauré, achat annulé, achat en attente, hors ligne au démarrage (l'état gardé vaut)
- [ ] Sur le web, Pro n'est jamais proposé
