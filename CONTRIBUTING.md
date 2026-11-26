# Contributing

## Branches

- `main`: production. **No direct pushes.**
- `staging`: development. **No direct pushes.**
- Every change goes through its own branch and a **pull request to `staging`**, which the maintainer reviews and
  merges.
- Releasing to production is a `staging` → `main` PR.

## Branch names

| Prefix | Use |
|---|---|
| `feature/…` | New feature |
| `fix/…` | Bug fix |
| `docs/…` | Documentation, spec |
| `chore/…` | Tooling, configuration, dependencies |
| `refactor/…` | Refactoring with no change in behaviour |
| `test/…` | Adding or fixing tests |
| `rule/…` | A change to a game rule (spec + engine) |

## Commits

- Short, explicit messages in the imperative mood (e.g. `Add deal engine`).
- No mention of assistant tools and no automatic co-author in commit messages or PR descriptions.

## Language

- **Everything in the repository is in English**: code, comments, test names, docs, specs, commits and PRs.
- The only exceptions are the app's user-facing texts (`app/lib/l10n/*.arb`, in French and Malagasy) and the
  original source material in `specs/source/`.

## Pull requests

- Title and description in English, following `.github/pull_request_template.md`.

## Method: SDD + TDD

1. A rule is first written in `specs/` with an id (`R-…`) and examples (`EX-…`).
2. Each example becomes a failing test (red). Then code makes it pass (green). Then refactor.
3. A PR that changes the engine's behaviour lists the rule ids it covers.

## Security

See [SECURITY.md](SECURITY.md): no secrets in Git, CI secrets in GitHub secrets, actions pinned by SHA.
