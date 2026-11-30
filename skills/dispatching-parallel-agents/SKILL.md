---
name: dispatching-parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
---

# Dispatching Parallel Agents

Delegate tasks to specialized agents with isolated context. Craft their instructions and context precisely so they stay focused and succeed. They never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

When you have multiple unrelated failures (different test files, different subsystems, different bugs), investigating them sequentially wastes time. Each investigation is independent and can happen in parallel.

**Core principle:** dispatch one agent per independent problem domain. Let them work concurrently.

## When to Use

Multiple failures? → Are they independent? No (related) → single agent investigates all. Yes → can they work in parallel? Yes → parallel dispatch. No (shared state) → sequential agents.

**Use when:** 3+ test files failing with different root causes; multiple subsystems broken independently; each problem can be understood without context from others; no shared state between investigations.

**Don't use when:** failures are related (fixing one might fix others); you need to understand the full system state; agents would interfere with each other.

## The Pattern

1. **Identify independent domains.** Group failures by what is broken (e.g. File A: tool approval flow; File B: batch completion; File C: abort functionality). Each domain is independent — fixing tool approval does not affect abort tests.
2. **Create focused agent tasks.** Each agent gets: **specific scope** (one test file or subsystem); **clear goal** (make these tests pass); **constraints** (don't change other code); **expected output** (summary of what you found and fixed).
3. **Dispatch in parallel.** Issue all subagent dispatches in the same response — they run in parallel. Multiple dispatch calls in one response = parallel execution. One per response = sequential.
4. **Review and integrate.** Read each summary; verify fixes do not conflict; run the full test suite; integrate all changes.

## Agent Prompt Structure

Good agent prompts are: (1) **focused** — one clear problem domain; (2) **self-contained** — all context needed to understand the problem; (3) **specific about output** — what the agent should return.

```markdown
Fix the 3 failing tests in src/agents/agent-tool-abort.test.ts:

1. "should abort tool with partial output capture" - expects 'interrupted at' in message
2. "should handle mixed completed and aborted tools" - fast tool aborted instead of completed
3. "should properly track pendingToolCount" - expects 3 results but gets 0

These are timing/race condition issues. Your task:

1. Read the test file and understand what each test verifies
2. Identify root cause - timing issues or actual bugs?
3. Fix by:
   - Replacing arbitrary timeouts with event-based waiting
   - Fixing bugs in abort implementation if found
   - Adjusting test expectations if testing changed behavior

Do NOT just increase timeouts - find the real issue.

Return: Summary of what you found and what you fixed.
```

## Common Mistakes

| ❌ | ✅ |
|---|---|
| Too broad: "Fix all the tests" — agent gets lost | Specific: "Fix agent-tool-abort.test.ts" — focused scope |
| No context: "Fix the race condition" — agent doesn't know where | Context: paste the error messages and test names |
| No constraints: agent might refactor everything | Constraints: "Do NOT change production code" or "Fix tests only" |
| Vague output: "Fix it" — you don't know what changed | Specific: "Return summary of root cause and changes" |

## When NOT to Use

Related failures (fixing one might fix others — investigate together first); need full context (understanding requires seeing the entire system); exploratory debugging (you don't know what is broken yet); shared state (agents would interfere — editing the same files, using the same resources).

## Verification

After agents return: (1) review each summary — understand what changed; (2) check for conflicts — did agents edit the same code?; (3) run the full suite — verify all fixes work together; (4) spot-check — agents can make systematic errors.
