# 26: Retours du propriétaire sur la v1.6 (v1.6.1)

**Status:** done
**Blocked by:** (rien)

Cinq demandes, branche `v1.6.1`, tests d'abord.

1. Espacement : des gaps nommés dans `DartsSpace` (`sectionAbove` 24, `sectionBelow` 8, `itemGap` 8, `fieldGap` 16), un widget `SectionTitle`, appliqués à Réglages, Nouvelle session (3 étapes), Mon compte, Amis, Joueurs, Jouer, filtres des stats, historique. DESIGN.md mis à jour. Test `test/ui/spacing_test.dart` ; la matrice de débordement reste verte.
2. Même nom partout : plus de refus (`PlayerNameProblem.taken` supprimé, les clés `setupNameTaken`, `accountOwnNameTaken`, `playersRestoreTaken` aussi), plus de fusion par nom à la synchro, plus de « Bob 2 », plus de « Ana (2) » à la copie gardée. Adoption du joueur propre par nom seulement si un seul joueur non ami porte le nom. ADR 0008 et 0012 amendés (2026-12-08).
3. Le bouton du compte est la dernière action de la barre (Historique, Stats). Test sur chaque onglet.
4. Réglage « Saisie sur la cible » (`boardEntry`, défaut `false`) : « Cible » n'est proposé en partie que s'il est actif. Le Cricket sur la cible (`CricketInput.board`) n'est pas touché. SCHEMA.md.
5. Choix des joueurs : badge de compte (amis et joueur propre, libellé « A un compte ») et « Ajouter un ami » (même dialogue que l'écran Amis, `showAddFriendDialog`), la liste se rafraîchit après une synchro. Caché hors connexion ou déconnecté.

## Comments

Tests retirés ou adaptés : voir le rapport de l'étape 8. Suivi : l'ancien test « deux ajouts rapides d'un même nom » (contrat du catalogue) est supprimé (plus de refus) ; le paramètre `ownPlayerId` de `SyncLocal.applyPlayers` n'est plus utilisé par le magasin Drift mais reste dans l'interface (les tests le vérifient) : à retirer plus tard.
