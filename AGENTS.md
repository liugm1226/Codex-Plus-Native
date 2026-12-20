# Codex-Plus-Native Project Instructions

These instructions apply to every future modification of this repository.

## Branch and delivery policy

- `main` is the primary trunk and default branch.
- Supported release branches are not created yet. Continue committing validated changes to `main`.
- After every code or documentation change:
  1. Run the relevant build, syntax checks, Swift self-tests, and Chrome UI regression tests.
  2. Run privacy/secret checks and review `git status`, `git diff --check`, and the staged file list.
  3. Commit only verified source changes.
  4. Push the verified commit to `origin/main`.
- Never push failing, unverified, or partially generated changes.

## Repository visibility and permissions

- The repository is public, but only repository members with explicit write access may submit branches or merge code.
- Do not weaken branch protection, re-enable forks, or grant collaborators write access without explicit user approval.
- The owner/admin may push verified automation commits directly to `main`; non-admin write members use pull requests.

## Release policy

- Do not create GitHub Releases, GitHub Packages, version tags, or DMG installers yet.
- Do not upload binary artifacts to GitHub during the current stabilization phase.
- Only after the project is declared stable and a version is assigned may a versioned DMG be built, signed, checksummed, and published to GitHub Releases.

## Security and privacy

- Never commit credentials, tokens, cookies, private keys, `.env` files, signing identities, local backups, or personal paths.
- Keep `backups/`, `dist/`, `signing/`, `Resources/ChatGPTKeychainHelper`, `tools/rcodesign`, certificates, and key material excluded by `.gitignore`.
- Test and preview fixtures must use generic placeholder identities and `/tmp/chatgpt-plus/...` paths.
- Use the GitHub noreply identity for commits.
- Re-scan the complete staged diff and commit history before making any visibility or permission change.
