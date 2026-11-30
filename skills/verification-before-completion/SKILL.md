---
name: verification-before-completion
description: Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verification commands and confirming output before making any success claims; evidence before assertions always
---

# Verification Before Completion

**Core principle:** evidence before claims, always. **Violating the letter of this rule is violating the spirit of this rule.**

## The Iron Law

```
NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE
```

If you haven't run the verification command in this message, you cannot claim it passes.

## The Gate Function

BEFORE claiming any status or expressing satisfaction: (1) **IDENTIFY** what command proves this claim; (2) **RUN** the FULL command (fresh, complete); (3) **READ** the full output, check exit code, count failures; (4) **VERIFY** — does the output confirm the claim? If NO, state the actual status with evidence; if YES, state the claim WITH evidence; (5) **ONLY THEN** make the claim. Skip any step = lying, not verifying.

## Common Failures

| Claim | Requires | Not Sufficient |
|-------|----------|----------------|
| Tests pass | Test command output: 0 failures | Previous run, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build command: exit 0 | Linter passing, logs look good |
| Bug fixed | Test original symptom: passes | Code changed, assumed fixed |
| Regression test works | Red-green cycle verified | Test passes once |
| Agent completed | VCS diff shows changes | Agent reports "success" |
| Requirements met | Line-by-line checklist | Tests passing |

## Red Flags — STOP

Using "should", "probably", "seems to"; expressing satisfaction before verification ("Great!", "Perfect!", "Done!"); about to commit/push/PR without verification; trusting agent success reports; relying on partial verification; thinking "just this once"; tired and wanting work over; **ANY wording implying success without having run verification**.

## Rationalization Prevention

| Excuse | Reality |
|--------|---------|
| "Should work now" | RUN the verification |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Agent said success" | Verify independently |
| "I'm tired" | Exhaustion ≠ excuse |
| "Partial check is enough" | Partial proves nothing |
| "Different words so rule doesn't apply" | Spirit over letter |

## Key Patterns

- **Tests:** ✅ run test command, see 34/34 pass, "All tests pass" — ❌ "Should pass now" / "Looks correct".
- **Regression tests (TDD red-green):** ✅ write → run (pass) → revert fix → run (MUST FAIL) → restore → run (pass) — ❌ "I've written a regression test" without red-green verification.
- **Build:** ✅ run build, see exit 0, "Build passes" — ❌ "Linter passed" (linter doesn't check compilation).
- **Requirements:** ✅ re-read plan → checklist → verify each → report gaps or completion — ❌ "Tests pass, phase complete".
- **Agent delegation:** ✅ agent reports success → check VCS diff → verify changes → report actual state — ❌ trust agent report.

## When To Apply

**ALWAYS before:** ANY variation of success/completion claims; ANY expression of satisfaction; ANY positive statement about work state; committing, PR creation, task completion; moving to the next task; delegating to agents. **Applies to:** exact phrases, paraphrases and synonyms, implications of success, ANY communication suggesting completion/correctness.
