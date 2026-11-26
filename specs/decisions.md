# Décisions de spec

## Source de vérité

**Le code du moteur de référence** [`giretra/giretra`](https://github.com/giretra/giretra)
(`src/Giretra.Core`, commit `61119b7`), sur décision du mainteneur (« prends celle du code »).
Les réponses données pendant les versions v0.x de la spec sont remplacées par ce code.

Fichiers de référence lus :

| Domaine | Fichier de référence |
|---|---|
| Coupe, paquet | `Cards/Deck.cs`, `State/DealState.cs`, `GameManager.cs` |
| Ramassage | `State/HandState.cs` (`CollectDeck`) |
| Négociation | `Negotiation/NegotiationEngine.cs`, `State/NegotiationState.cs`, `GameModes/GameMode.cs` |
| Jeu des plis | `Play/PlayValidator.cs`, `Play/CardComparer.cs` |
| Décompte, capot | `Scoring/ScoringCalculator.cs`, `GameModes/GameMode.cs` |
| Fin de partie | `State/MatchState.cs` |

## Écarts entre la doc de référence (`docs/RULES.md`) et son code

Nous suivons le **code**.

| Sujet | `docs/RULES.md` dit | Le code fait (retenu) | Règle |
|---|---|---|---|
| Accepter Trèfle / Sans Atout côté adverse | Vaut un Contré automatique (×2) | **Verrouille** les annonces, ×1. Trèfle vaut 32 de base | R-BID-08, R-SCORE-02 |
| Surcontré en Trèfle | Interdit | **Autorisé** (seul Sans Atout est interdit) | R-BID-10 |
| Accepter l'enchère de son équipe en Trèfle / Sans Atout | Interdit | **Autorisé** | R-BID-06 |
| Partage Tout Atout | Arrondi au supérieur, 132/126 → 14-12 | **Arrondi au plus proche**, 132/126 → 13-13 → 0-0, plafond 20-6, défense < 6 → 26-0 | R-SCORE-09 |
| Tout Atout contré | (non précisé) | **Pas de partage** : 26 × multiplicateur au gagnant | R-SCORE-07 |
| Annoncer après avoir dit Bonne | Interdit pour toute la donne | Interdit **jusqu'à la prochaine annonce** : la liste des « Bonne » est remise à zéro à chaque annonce (`NegotiationState.ApplyAnnouncement`) | R-BID-06 |

## Choix propres à l'application

| Sujet | Décision |
|---|---|
| Sens de jeu | **Sens inverse des aiguilles d'une montre** (retour des joueurs). Le joueur suivant est à droite : Sud → Est → Nord → Ouest. Les exemples de la spec ont été mis à jour (Est ↔ Ouest) — R-SETUP-03 |
| Premier mélange | Aléatoire, une seule fois au lancement de la table (R-DEAL-01) |
| Premier donneur | Tiré au hasard (R-DEAL-08) |
| Coupe à l'écran | À définir avec l'UI. Le moteur accepte toute coupe valide (6 à 26, dessus ou dessous) |
| Décalage aléatoire de la coupe (±1 carte, fait par le serveur de référence) | Pas dans le moteur : c'est une option anti-triche de serveur, à décider plus tard |
| Capot Couleur en points (option `colourSweepMatchPoints` de la référence) | Hors périmètre : on garde la règle normale (victoire immédiate) |

## Vocabulaire

Les termes de l'interface (fr / mg) sont repris dans [vocabulary.md](vocabulary.md).
