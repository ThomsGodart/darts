# Spec `account` : compte plus clair

**Status:** waiting-for-approval

## Objectif

On voit qu'on est connecté, on se déconnecte et on règle son compte en un geste, et chaque joueur a son avatar.

## Décisions (Q4, Q5, Q6, Q3)

- **Barre du haut** : avatar en haut à droite des écrans principaux. Menu : nom, Mon compte, Réglages, Se déconnecter. Déconnecté : icône vide, « Se connecter ».
- **Accueil** : « Bonjour {nom} » quand on est connecté.
- **Nom par défaut** : le nom complet donné par Google s'il y en a un, sinon l'email avant le @ (déjà le cas, à garder et tester). Modifiable.
- **Avatars** : chaque joueur (le sien et les autres) a une icône parmi 12 (fléchette, cible, mouche, trophée, flamme, couronne, viseur, éclair, étoile, crâne, bière, fusée) et une couleur parmi 10. Défaut : icône et couleur tirées du nom, stables. Affiché dans la liste des joueurs, le tableau des scores, l'historique. Synchronisé avec le compte (colonnes sur `players`).
- **Inscription** : après « Créer un compte », toujours le même message : « Si un compte existe déjà avec cet email, vous ne recevrez rien : essayez de réinitialiser le mot de passe. » L'app ne dit jamais si un email a un compte.
- **Mot de passe oublié** : lien visible sous le champ mot de passe, sur l'écran d'accueil et dans Mon compte.
- **Mon compte** repensé : en-tête avatar + nom (modifier), email, état de la synchro, Se déconnecter, Supprimer le compte (en bas, séparé).

## Critères d'acceptation

- [ ] Connecté, chaque écran principal montre l'avatar ; le menu déconnecte en deux touchers (avec la confirmation existante si des changements ne sont pas envoyés).
- [ ] Accueil : « Bonjour Thomas Godart » (Google) ou « Bonjour ana » (ana@example.com).
- [ ] Choisir icône et couleur d'un joueur ; le choix arrive sur un autre appareil du compte.
- [ ] Contraste icône/fond au moins 3:1 pour chaque couleur, en clair et en sombre (test).
- [ ] Inscription avec un email déjà pris : même message qu'un email neuf.
- [ ] Lien « Mot de passe oublié ? » visible sans défiler sur un écran de 360 × 640.
- [ ] Migration locale (Drift) et serveur (Supabase) pour `avatar_icon`, `avatar_color`.
