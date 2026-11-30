---
name: requesting-code-review
description: Use when completing tasks, implementing major features, or before merging to verify work meets requirements
---

# Requesting Code Review

Dispatch a code reviewer subagent to catch issues before they cascade. The reviewer gets precisely crafted context for evaluation — never your session's history.

**Core principle:** review early, review often.

## When to Request Review

**Mandatory:** after each task in subagent-driven development; after completing a major feature; before merge to main. **Optional but valuable:** when stuck (fresh perspective); before refactoring (baseline check); after fixing a complex bug.

## How to Request

1. **Get git SHAs:** `BASE_SHA=$(git rev-parse HEAD~1)` (or `git merge-base origin/main HEAD`); `HEAD_SHA=$(git rev-parse HEAD)`.
2. **Dispatch a code reviewer subagent** (`general-purpose`), filling the template at [code-reviewer.md](code-reviewer.md). Placeholders: `{DESCRIPTION}` — brief summary of what you built; `{PLAN_OR_REQUIREMENTS}` — what it should do; `{BASE_SHA}` — starting commit; `{HEAD_SHA}` — ending commit.
3. **Act on feedback:** fix Critical issues immediately; fix Important issues before proceeding; note Minor issues for later; push back if the reviewer is wrong (with reasoning).

Example: after Task 2, BASE_SHA = the Task 1 commit, HEAD_SHA = `git rev-parse HEAD`; DESCRIPTION "Added verifyIndex() and repairIndex() with 4 issue types", PLAN_OR_REQUIREMENTS "Task 2 from docs/superpowers/plans/deployment-plan.md". Reviewer returns strengths + issues (e.g. Important: missing progress indicators; Minor: magic number 100 for reporting interval) and an assessment. Fix the progress indicators, then continue to Task 3.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "I'll just review the diff myself instead of dispatching a reviewer" | You're the coordinator — reviewing the diff inline burns the context window you need to keep driving the work. Dispatch a reviewer subagent: the diff and the evaluation live in its context, and only the findings come back to you. |
| "The reviewer needs my whole session history to understand the change" | Hand it precisely crafted context, never your session's history. That keeps the reviewer on the work product, not your thought process. |

## Red Flags

**Never:** skip review because "it's simple"; ignore Critical issues; proceed with unfixed Important issues; argue with valid technical feedback. **If the reviewer is wrong:** push back with technical reasoning; show code/tests that prove it works; request clarification.

See template at: [code-reviewer.md](code-reviewer.md)
