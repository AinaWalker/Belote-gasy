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
| Décompte, capot, fin de partie | `R-SCORE`, `R-CAPOT`, `R-GAME` | à venir |
