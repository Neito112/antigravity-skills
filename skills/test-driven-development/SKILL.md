---
name: test-driven-development
description: Use when implementing any feature or bugfix, before writing implementation code
---

# Test-Driven Development (TDD)

Write the test first. Watch it fail. Write minimal code to pass.

**Core principle:** if you didn't watch the test fail, you don't know if it tests the right thing. **Violating the letter of the rules is violating the spirit of the rules.**

## When to Use

**Always:** new features, bug fixes, refactoring, behavior changes. **Exceptions (ask your human partner):** throwaway prototypes, generated code, configuration files. Thinking "skip TDD just this once"? Stop. That's rationalization.

## The Iron Law

```
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```

Write code before the test? Delete it. Start over. **No exceptions:** don't keep it as "reference"; don't "adapt" it while writing tests; don't look at it; delete means delete. Implement fresh from tests. Period.

## Red-Green-Refactor

RED (write failing test) → verify it fails correctly → GREEN (minimal code) → verify it passes, all green → REFACTOR (clean up, stay green) → next test.

### RED — Write Failing Test

One minimal test showing what should happen: one behavior, clear name, real code (no mocks unless unavoidable). Good: `test('retries failed operations 3 times', ...)` asserting the real `retryOperation` returns 'success' after 3 attempts. Bad: `test('retry works', ...)` asserting a mock was called 3 times — vague name, tests the mock not the code.

### Verify RED — Watch It Fail (MANDATORY, never skip)

```bash
npm test path/to/test.test.ts
```

Confirm: the test fails (not errors); the failure message is expected; it fails because the feature is missing (not typos). **Test passes?** You are testing existing behavior — fix the test. **Test errors?** Fix the error, re-run until it fails correctly.

### GREEN — Minimal Code

Write the simplest code to pass the test — e.g. a `retryOperation` loop that tries 3 times and rethrows on the last. Do NOT add options like `maxRetries`, `backoff`, `onRetry` (over-engineered, YAGNI). Don't add features, refactor other code, or "improve" beyond the test.

### Verify GREEN — Watch It Pass (MANDATORY)

```bash
npm test path/to/test.test.ts
```

Confirm: the test passes; other tests still pass; output is pristine (no errors, warnings). **Test fails?** Fix the code, not the test. **Other tests fail?** Fix now. **"Other tests" means the project's suite, not just your file.** Before you call the change done, run the project's test command (bare `pytest`, `npm test`, `cargo test` — whatever the repo uses) even when your task named only one test file. A scope statement bounds the deliverable, not your verification. Any failure that run shows — including one you didn't cause — goes in your report by name; a red test you watched scroll past and didn't mention is a report falsified by omission.

### REFACTOR — Clean Up

After green only: remove duplication, improve names, extract helpers. Keep tests green. Don't add behavior. Then repeat: next failing test for the next feature.

## Good Tests

| Quality | Good | Bad |
|---------|------|-----|
| **Minimal** | One thing. "and" in the name? Split it. | `test('validates email and domain and whitespace')` |
| **Clear** | Name describes behavior | `test('test1')` |
| **Shows intent** | Demonstrates the desired API | Obscures what code should do |

When writing or changing any test, read [writing-good-tests.md](writing-good-tests.md): name the production change that would make the test fail — before writing it; assert on real behavior, never on mock behavior; keep test-only code in test utilities, out of production classes; understand a dependency's side effects before mocking it.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Too simple to test" | Simple code breaks. Test takes 30 seconds. |
| "I'll test after" | Tests written after pass immediately — which proves nothing. You never watched it fail, so you never proved it can catch the bug. |
| "Tests after achieve same goals" | Tests-after answer "what does this do?"; tests-first answer "what should this do?" Tests written after are biased by the code you already wrote. |
| "Already manually tested" | Manual testing is ad-hoc: no record, no re-run, easy to forget cases. "Worked when I tried it" ≠ comprehensive. |
| "Deleting X hours is wasteful" | Sunk cost fallacy. Real choice: rewrite with TDD (high confidence) vs. keep it and bolt tests on after (low confidence, likely bugs). |
| "Keep as reference, write tests first" | You'll adapt it. That's testing after. Delete means delete. |
| "Need to explore first" | Fine. Throw away exploration, start with TDD. |
| "Test hard = design unclear" | Listen to the test. Hard to test = hard to use. |
| "TDD will slow me down" | TDD IS the pragmatic path: catches bugs before commit, prevents regressions, lets you refactor without fear. Shortcuts mean debugging in production — slower, not faster. |
| "Manual test faster" | Manual doesn't prove edge cases. You'll re-test every change. |
| "Existing code has no tests" | You're improving it. Add tests for existing code. |

## Red Flags — STOP and Start Over

Code before test; test after implementation; test passes immediately; can't explain why the test failed; tests added "later"; rationalizing "just this once"; "I already manually tested it"; "Tests after achieve the same purpose"; "It's about spirit not ritual"; "Keep as reference" or "adapt existing code"; "Already spent X hours, deleting is wasteful"; "TDD is dogmatic, I'm being pragmatic"; "This is different because...". **All of these mean: delete code. Start over with TDD.**

## Example: Bug Fix

**Bug:** empty email accepted. **RED:** `test('rejects empty email', ...)` — `submitForm({email: ''})` should return `{error: 'Email required'}`. **Verify RED:** `npm test` → FAIL: expected 'Email required', got undefined. **GREEN:** in `submitForm`, `if (!data.email?.trim()) return {error: 'Email required'}`. **Verify GREEN:** `npm test` → PASS. **REFACTOR:** extract validation for multiple fields if needed.

## Verification Checklist

Before marking work complete: every new function/method has a test; watched each test fail before implementing; each test failed for the expected reason (feature missing, not typo); wrote minimal code to pass each test; all tests pass; output pristine (no errors, warnings); tests use real code (mocks only if unavoidable); edge cases and errors covered. Can't check all boxes? You skipped TDD. Start over.

## When Stuck

| Problem | Solution |
|---------|----------|
| Don't know how to test | Write the wished-for API. Write the assertion first. Ask your human partner. |
| Test too complicated | Design too complicated. Simplify the interface. |
| Must mock everything | Code too coupled. Use dependency injection. |
| Test setup huge | Extract helpers. Still complex? Simplify the design. |

## Debugging Integration

Bug found? Write a failing test reproducing it. Follow the TDD cycle. The test proves the fix and prevents regression. Never fix bugs without a test.

## Final Rule

```
Production code → test exists and failed first
Otherwise → not TDD
```

No exceptions without your human partner's permission.
