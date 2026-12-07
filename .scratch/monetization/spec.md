# Monétisation : une version Pro achetée une fois

**Status:** needs-info

Demande du 2026-12-07 : « prepare the project for monetization, pick the best choice ». Décision : ADR 0010.

## Choix

Gratuit, sans publicité, avec un achat unique non consommable, **Darts Pro** (produit `pro`), qui débloque des extras. Pas d'abonnement, pas de pub.

Pourquoi :

- **Pas de pub.** On joue debout devant la cible, téléphone posé : une interstitielle entre deux volées gêne au pire moment. La fiche promet « Gratuit, sans pub » et la fiche Data safety « No ads SDK » : une régie (AdMob) ajoute un identifiant publicitaire, un consentement RGPD (bandeau UMP) et une fiche Data safety plus lourde, pour quelques euros par mois sur une audience de niche.
- **Pas d'abonnement.** Un abonnement se justifie par un service qui coûte chaque mois. L'app est hors ligne ; seul le compte coûte (le VPS), et quelques euros par mois. Un compteur de fléchettes payé chaque mois fait fuir et donne de mauvais avis.
- **Achat unique.** Le modèle attendu pour un outil : on paie une fois, c'est à soi, sur tous ses appareils du même store (« Restaurer mes achats »). Commission Google et Apple de 15 % (programmes petits développeurs, moins de 1 M$ par an).

## Gratuit et Pro (à confirmer)

Règle : rien de ce qui est gratuit aujourd'hui ne devient payant. Retirer une fonction aux gens qui l'ont déjà donne des avis à une étoile.

| Gratuit (comme aujourd'hui) | Pro (nouveau) |
|---|---|
| Tous les jeux, hors ligne | Statistiques détaillées par joueur dans le temps (moyennes, % de checkout, progression) |
| Historique, reprise, revanche | Export de l'historique (CSV) |
| Partage d'une session à l'écran | Thèmes de couleur |
| Compte et synchronisation | |

À trancher : la synchronisation reste gratuite (c'est le choix ci-dessus) ou passe en Pro pour payer le VPS.

## Prix

3,99 € (palier Play et App Store), prix locaux par parité de pouvoir d'achat (modèles de prix de la Play Console). Pas d'essai : les fonctions gratuites en tiennent lieu.

## Plateformes

- Android : Google Play Billing, par le plugin `in_app_purchase`.
- iOS : StoreKit, par le même plugin.
- Web : pas d'achat. Le web reste la version gratuite ; Pro n'y est pas proposé.

## Hors champ

Vérification des reçus côté serveur, Pro lié au compte plutôt qu'au store, codes promo, pub, abonnements.
