# Security

## Reporting a vulnerability

Do not open a public issue. Use the repository's **Security → Report a vulnerability** tab (private report), or
contact the maintainer directly.

## Current state of the app

- The app is **fully offline**: no network calls, no account, no personal data collected.
- The release build requests **no Android permission at all** (not even Internet). The Internet permission only
  exists in debug and profile builds, for Flutter's development tools.

## Project rules

### Secrets (keys, passwords, tokens)

- **No secrets in the code or in Git**, history included. `.gitignore` excludes `.env`, `*.jks`, `*.keystore`,
  `key.properties`, `*.pem`, etc.
- Secrets the CI needs (Android signing key, future API keys) go in the repository's
  **Settings → Secrets and variables → Actions**. Workflows read them with `${{ secrets.NAME }}`, and they are
  never printed in the logs.
- A `.env.example` file (with no real values) may document the expected variables.
- If a secret is committed by mistake: **revoke and regenerate it immediately**. Deleting it from Git is not enough,
  because it stays in the history.

### Android signing

- Current APKs are signed with the **debug key**: for testing only.
- For the Play Store: create a dedicated upload key, keep it outside the repository (with a safe backup), and give it
  to the CI through GitHub secrets (base64-encoded keystore + passwords).

### Continuous integration

- Every workflow declares `permissions: contents: read` (least privilege).
- External actions are **pinned by SHA** (with the version in a comment), so that a tag moved upstream cannot inject
  code.
- **Dependabot** opens weekly PRs to `staging` with updates for the actions and the Dart packages.

### Branches

- `main` and `staging` only receive PRs reviewed by the maintainer. To enable on GitHub:
  **Settings → Rules → Rulesets** (PR required, no force push, no deletion).

## Planned for online multiplayer

See [`docs/plans/multiplayer.md`](docs/plans/multiplayer.md). In short:

- The server is authoritative. It deals, validates every move with the engine, and sends each player **only their
  own cards**.
- Player authentication, rate limiting, encrypted traffic (TLS).
- Anti-cheat on the cut (the reference site shifts each cut by one random card).
- Server-side random draws with a cryptographic generator (`Random.secure()`).
