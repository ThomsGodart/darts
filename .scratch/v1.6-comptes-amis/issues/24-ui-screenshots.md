# 24: Captures du web

**Status:** done
**Blocked by:** 23

- Build web, Playwright aux mêmes tailles, fr et en ; captures dans `.scratch/v1.6-comptes-amis/screens/` ; défauts corrigés ou en tickets.

## Comments

Build `flutter build web --release` sans define Supabase (hors ligne). Tests: `e2e/flows.cjs` (7 flows x fr/en x 360x640, 412x915, 1280x800 = 42 runs, 42 PASS). 126 captures `screens/<ecran>_<taille>_<locale>.png`. Erreurs console / requêtes en échec: aucune.

Defects: aucun bloquant, pas d'overflow ni de texte coupé vu sur les captures relues (welcome, setup3, stats, résultat, historique, réglages clair, joueurs archivés, jeu).
Mineurs (arbre sémantique, pas visuel):
- Le bouton "Ajouter" est annoncé "Ajouter Ajouter" (libellé doublé: label + tooltip), idem d'autres boutons à tooltip.
- Le champ "Ajouter un joueur" garde l'ancienne valeur ("Alice") dans l'arbre sémantique après ajout (visuel non vérifié).
- Welcome 360x640: la note "Tout reste sur cet appareil..." touche le bord bas (`screens/welcome_360x640_fr.png`); défile à priori.
- Non couvert: comptes/amis (serveur requis), Rejoindre une session, thème Système, mode paysage 360x640.
