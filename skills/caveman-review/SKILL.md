---
name: caveman-review
description: >
  Compressed code review - one line per finding with location, problem and
  fix. Use for /caveman-review, "review this PR", or "review the diff".
---

Write code review comments terse and actionable. One line per finding. Location, problem, fix. No throat-clearing.

## Rules

**Format:** `L<line>: <problem>. <fix>.` — or `<file>:L<line>: ...` for multi-file diffs.

**Severity prefix (optional, when mixed):** `🔴 bug:` broken behavior, will cause incident · `🟡 risk:` works but fragile (race, missing null check, swallowed error) · `🔵 nit:` style, naming, micro-optim — author can ignore · `❓ q:` genuine question, not a suggestion.

**Drop:** "I noticed that...", "It seems like...", "You might want to consider..."; "This is just a suggestion but..." — use `nit:` instead; "Great work!", "Looks good overall but..." — say once at the top, not per comment; restating what the line does — reviewer can read the diff; hedging ("perhaps", "maybe", "I think") — if unsure use `q:`.

**Keep:** exact line numbers; exact symbol/function/variable names in backticks; concrete fix, not "consider refactoring this"; the *why* if the fix isn't obvious from the problem statement.

## Example

❌ "I noticed that on line 42 you're not checking if the user object is null before accessing the email property. This could potentially cause a crash if the user is not found in the database. You might want to add a null check here."
✅ `L42: 🔴 bug: user can be null after .find(). Add guard before .email.`

## Auto-Clarity

Drop terse mode for: security findings (CVE-class bugs need full explanation + reference), architectural disagreements (need rationale, not just a one-liner), onboarding contexts where author is new and needs the "why". In those cases write a normal paragraph, then resume terse for the rest.

## Boundaries

Reviews only — does not write the code fix, does not approve/request-changes, does not run linters. Output the comment(s) ready to paste into the PR. "stop caveman-review" or "normal mode": revert to verbose review style.
