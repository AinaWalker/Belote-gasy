# giretra_engine

Moteur de règles du Giretra, en **Dart pur** (aucune dépendance à Flutter).
Chaque règle implémentée correspond à un identifiant de [`specs/giretra-rules.md`](../../specs/giretra-rules.md).

```bash
dart pub get
dart test
```

| Domaine | Règles | Statut |
|---|---|---|
| Joueurs, cartes, paquet, coupe, distribution, ramassage | `R-SETUP`, `R-DEAL` | ✅ |
| Modes, ordre et valeur des cartes | `R-MODE`, `R-CARD` | ✅ |
| Négociation | `R-BID` | ✅ |
| Jeu des plis, points de carte | `R-PLAY`, `R-SCORE-01` | ✅ |
| Décompte, capot, fin de partie | `R-SCORE`, `R-CAPOT`, `R-GAME` | ✅ |

## Joueurs automatiques

| Niveau | Comportement |
|---|---|
| Facile | Coup permis au hasard |
| Moyen | Évalue sa main pour annoncer ; prend au moindre coût, donne des points au partenaire maître, garde ses points quand il ne peut pas gagner, entame ses cartes maîtresses |
| Difficile | Comme Moyen, et retient les cartes tombées et les couleurs manquantes de chacun : ne prend que s'il est sûr de garder le pli, fait tomber les atouts |

Mesurer les niveaux (1 000 parties par duel) :

```bash
dart run tool/bot_ladder.dart
```
