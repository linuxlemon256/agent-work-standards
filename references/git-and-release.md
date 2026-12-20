# Git Push, README Hygiene, and Release Sync

Read this reference before any `git push` to a remote repository or when preparing a tag or release.

## 1. Pre-push README hygiene check

Before pushing, verify `README.md` (and any translated sibling such as `README.zh-CN.md`) meets open-source presentation standards and matches the current codebase:

- **Header and metadata:** Clear title, one-line tagline, key status badges (Release, License, tools/platforms), and language switcher when bilingual.
- **Structured layout:** Concise overview (with architecture diagram when helpful), Quick Start with prerequisites and `<details>`-folded long tables or scripts, module or feature table, accurate repository layout matching actual files, verification/FAQ, updating/uninstall steps, and License.
- **Accuracy and redaction:** No broken relative links, no outdated module lists, and no leaked credentials, internal addresses, or host-specific paths.
- Update `README.md` (and translations) before pushing if anything has drifted.

## 2. Tag and release sync check

- Check existing local tags and remote releases (for example `git tag --list` and `gh release list`).
- If the push introduces user-facing features, breaking changes, or milestone updates that are not yet reflected in a release:
  - Report the release gap clearly to the user.
  - Create or update the tag and release notes when authorized, or ask the user whether to publish a new release.
- Never silently force-push or overwrite published release tags without explicit user authorization.
