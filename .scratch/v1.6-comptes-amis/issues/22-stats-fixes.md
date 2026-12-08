# 22: Corrections des stats

**Status:** done
**Blocked by:** 21, 19

- Corrections retenues de la revue.
- Stats d'un joueur avec compte : toutes les sessions où apparaît son joueur propre, chez lui ou chez un ami, sauf masquées.
- Tests.

## Comments

- 2026-12-08 : décisions du propriétaire : égalité au meilleur score = victoire partagée pour chaque joueur à égalité, écran de fin « Égalité » (E3) ; une volée bust compte les fléchettes lancées en saisie fléchette par fléchette, 3 en saisie du total (E4, règle actuelle, à écrire) ; E5 gardé.
- 2026-12-08 : fait. E1 MPR de l'écran lit `CricketScore.roundMarks` (même règle que `marksHit`) ; E2 puce de format (`StatsQuery.format`, `gameFormat`), X01 garde son filtre de score de départ ; E3 `winnersOf` + écran « Égalité » + stats ; E4 règle gardée, testée, documentée dans CONTEXT.md ; E5 inchangé ; sessions d'amis : nom du catalogue prime, copie gardée non comptée en double. Non fait : écran limité au catalogue et alias linked_to (déjà résolu à la lecture par le dépôt). Tests : test/session/stats_fixes_test.dart, golf tie widget test.
