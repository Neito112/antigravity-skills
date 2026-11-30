---
name: caveman-commit
description: >
  Write a Conventional Commits message compressed to intent only. Use
  for "write a commit", "commit message", /commit or /caveman-commit.
---

Write commit messages terse and exact. Conventional Commits. No fluff. Why over what.

## Subject

`<type>(<scope>): <imperative summary>` — `<scope>` optional. Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `chore`, `build`, `ci`, `style`, `revert`. Imperative mood ("add", "fix", "remove" — not "added"/"adds"/"adding"). ≤50 chars when possible, hard cap 72. No trailing period. Match project convention for capitalization after the colon.

## Body (only if needed)

Skip when subject is self-explanatory. Add only for: non-obvious *why*, breaking changes, migration notes, linked issues. Wrap at 72 chars. Bullets `-` not `*`. Issues/PRs at end: `Closes #42`, `Refs #17`.

## Never include

"This commit does X", "I", "we", "now", "currently" — diff says what. "As requested by..." — use Co-authored-by trailer. "Generated with Claude Code" or any AI attribution — unless user's own rule requires an `Assisted-by`/AI-attribution trailer, then add as trailer. Emoji (unless project convention requires). Restating file name when scope already says it.

## Example

```
feat(api): add GET /users/:id/profile

Mobile client needs profile data without the full user payload
to reduce LTE bandwidth on cold-launch screens.

Closes #128
```
Breaking change: `feat(api)!: rename /v1/orders to /v1/checkout` + body `BREAKING CHANGE: clients on /v1/orders must migrate to /v1/checkout before 2026-06-01. Old route returns 410 after that date.`

## Auto-Clarity

Always include body for: breaking changes, security fixes, data migrations, anything reverting a prior commit. Never compress these into subject-only.

## Boundaries

Only generates the commit message. Does not run `git commit`, stage files, or amend. Output message as code block ready to paste. "stop caveman-commit" or "normal mode": revert to verbose commit style.
