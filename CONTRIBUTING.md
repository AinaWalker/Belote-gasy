# Contribuer

## Branches

- `main` : production. **Aucun push direct.**
- `staging` : développement. **Aucun push direct.**
- Tout changement passe par une branche dédiée et une **pull request vers `staging`**,
  relue et mergée par le mainteneur.
- La mise en production se fait par une PR `staging` → `main`.

## Nommage des branches

| Préfixe | Usage |
|---|---|
| `feature/…` | Nouvelle fonctionnalité |
| `fix/…` | Correction de bug |
| `docs/…` | Documentation, spec |
| `chore/…` | Outillage, configuration, dépendances |
| `refactor/…` | Refactoring sans changement de comportement |
| `test/…` | Ajout ou correction de tests |

## Commits

- Messages courts et explicites, à l'impératif (ex. `Add deal engine`).
- Aucune mention d'outil d'assistance ni de co-auteur automatique dans les messages
  de commit ou les descriptions de PR.

## Pull requests

- Titre et description **en anglais**, en suivant le modèle `.github/pull_request_template.md`.

## Méthode : SDD + TDD

1. La règle est d'abord écrite dans `specs/` avec un identifiant (`R-…`) et des exemples (`EX-…`).
2. Chaque exemple devient un test qui échoue (rouge), puis le code le fait passer (vert), puis refactor.
3. Une PR qui change le comportement du moteur référence les IDs de règles concernés.

## Sécurité

Voir [SECURITY.md](SECURITY.md) : aucun secret dans Git, secrets de CI dans les secrets GitHub,
actions épinglées par SHA.
