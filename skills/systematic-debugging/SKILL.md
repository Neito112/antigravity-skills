---
name: systematic-debugging
description: Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes
---

# Systematic Debugging

**Core principle:** ALWAYS find root cause before attempting fixes. Symptom fixes are failure. **Violating the letter of this process is violating the spirit of debugging.**

## The Iron Law

```
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

If you haven't completed Phase 1, you cannot propose fixes.

## When to Use

Any technical issue: test failures, bugs in production, unexpected behavior, performance problems, build failures, integration issues. **Especially when:** under time pressure; "just one quick fix" seems obvious; you have already tried multiple fixes; a previous fix did not work; you do not fully understand the issue. **Don't skip when:** the issue seems simple; you are in a hurry; a manager wants it fixed NOW (systematic is faster than thrashing).

## The Four Phases

Complete each phase before proceeding to the next.

### Phase 1: Root Cause Investigation

BEFORE attempting ANY fix:

1. **Read error messages carefully.** Don't skip past errors or warnings — they often contain the exact solution. Read stack traces completely; note line numbers, file paths, error codes.
2. **Reproduce consistently.** Can you trigger it reliably? What are the exact steps? Does it happen every time? If not reproducible, gather more data — don't guess.
3. **Check recent changes.** What changed that could cause this? Git diff, recent commits, new dependencies, config changes, environmental differences.
4. **Gather evidence in multi-component systems.** When the system has multiple components (CI → build → signing, API → service → database), BEFORE proposing fixes, add diagnostic instrumentation: for EACH component boundary, log what data enters and what exits, verify environment/config propagation, check state at each layer. Run once to gather evidence showing WHERE it breaks, then analyze the evidence to identify the failing component, then investigate that specific component. (Example: log whether a secret is SET in the workflow, in the build script's env, and the keychain state, then run the signing verbosely — this reveals which layer fails, e.g. secrets → workflow ✓, workflow → build ✗.)
5. **Trace data flow.** When the error is deep in a call stack, see `root-cause-tracing.md` in this directory for the full backward-tracing technique. Quick version: where does the bad value originate? What called this with the bad value? Keep tracing up until you find the source. Fix at the source, not at the symptom.

### Phase 2: Pattern Analysis

1. **Find working examples** — locate similar working code in the same codebase. What works that is similar to what is broken?
2. **Compare against references** — if implementing a pattern, read the reference implementation COMPLETELY. Don't skim; read every line. Understand the pattern fully before applying.
3. **Identify differences** — what is different between working and broken? List every difference, however small. Don't assume "that can't matter".
4. **Understand dependencies** — what other components does this need? What settings, config, environment? What assumptions does it make?

### Phase 3: Hypothesis and Testing

1. **Form a single hypothesis** — state clearly: "I think X is the root cause because Y". Write it down. Be specific, not vague.
2. **Test minimally** — make the SMALLEST possible change to test the hypothesis. One variable at a time. Don't fix multiple things at once.
3. **Verify before continuing** — did it work? Yes → Phase 4. No → form a NEW hypothesis. DON'T add more fixes on top.
4. **When you don't know** — say "I don't understand X". Don't pretend to know. Ask for help. Research more.

### Phase 4: Implementation

1. **Create a failing test case** — simplest possible reproduction; automated test if possible, one-off test script if no framework. MUST have before fixing. Use superpowers:test-driven-development for writing proper failing tests.
2. **Implement a single fix** — address the root cause identified. ONE change at a time. No "while I'm here" improvements. No bundled refactoring.
3. **Verify the fix** — test passes now? No other tests broken? Issue actually resolved? Use superpowers:verification-before-completion before claiming success.
4. **If the fix doesn't work** — STOP. Count: how many fixes have you tried? If < 3: return to Phase 1, re-analyze with new information. **If ≥ 3: STOP and question the architecture (step 5).** DON'T attempt fix #4 without architectural discussion.
5. **If 3+ fixes failed: question architecture.** Signs: each fix reveals new shared state/coupling/problem in a different place; fixes require "massive refactoring"; each fix creates new symptoms elsewhere. STOP and question fundamentals: is this pattern fundamentally sound? Are we "sticking with it through sheer inertia"? Should we refactor architecture vs. continue fixing symptoms? **Discuss with your human partner before attempting more fixes.** This is NOT a failed hypothesis — this is a wrong architecture.

## Red Flags — STOP and Follow Process

If you catch yourself thinking: "Quick fix for now, investigate later"; "Just try changing X and see if it works"; "Add multiple changes, run tests"; "Skip the test, I'll manually verify"; "It's probably X, let me fix that"; "I don't fully understand but this might work"; "Pattern says X but I'll adapt it differently"; "Here are the main problems: [lists fixes without investigation]"; proposing solutions before tracing data flow; **"One more fix attempt" (when already tried 2+)**; **each fix reveals a new problem in a different place**. **ALL of these mean: STOP. Return to Phase 1.** If 3+ fixes failed: question the architecture (Phase 4.5).

## Your Human Partner's Signals You're Doing It Wrong

- "Is that not happening?" — you assumed without verifying.
- "Will it show us...?" — you should have added evidence gathering.
- "Stop guessing" — you are proposing fixes without understanding.
- "Ultra-think this" — question fundamentals, not just symptoms.
- "We're stuck?" (frustrated) — your approach isn't working.

**When you see these:** STOP. Return to Phase 1.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "Issue is simple, don't need process" | Simple issues have root causes too. Process is fast for simple bugs. |
| "Emergency, no time for process" | Systematic debugging is FASTER than guess-and-check thrashing. |
| "Just try this first, then investigate" | First fix sets the pattern. Do it right from the start. |
| "I'll write test after confirming fix works" | Untested fixes don't stick. Test first proves it. |
| "Multiple fixes at once saves time" | Can't isolate what worked. Causes new bugs. |
| "Reference too long, I'll adapt the pattern" | Partial understanding guarantees bugs. Read it completely. |
| "I see the problem, let me fix it" | Seeing symptoms ≠ understanding root cause. |
| "One more fix attempt" (after 2+ failures) | 3+ failures = architectural problem. Question pattern, don't fix again. |

## Quick Reference

| Phase | Key Activities | Success Criteria |
|-------|---------------|------------------|
| **1. Root Cause** | Read errors, reproduce, check changes, gather evidence | Understand WHAT and WHY |
| **2. Pattern** | Find working examples, compare | Identify differences |
| **3. Hypothesis** | Form theory, test minimally | Confirmed or new hypothesis |
| **4. Implementation** | Create test, fix, verify | Bug resolved, tests pass |

## When Process Reveals "No Root Cause"

If systematic investigation reveals the issue is truly environmental, timing-dependent, or external: (1) you have completed the process; (2) document what you investigated; (3) implement appropriate handling (retry, timeout, error message); (4) add monitoring/logging for future investigation. **But:** 95% of "no root cause" cases are incomplete investigation.

## Supporting Techniques

In this directory: **`root-cause-tracing.md`** — trace bugs backward through the call stack to find the original trigger; **`defense-in-depth.md`** — add validation at multiple layers after finding root cause; **`condition-based-waiting.md`** — replace arbitrary timeouts with condition polling.
