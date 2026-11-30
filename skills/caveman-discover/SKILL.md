---
name: caveman-discover
description: >
  Find and label every LLM workflow in the repository so Caveman Cloud groups spend by workflow
  instead of one bucket. Use for "discover workflows" or breaking LLM spend down by workflow.
---

Label this repo's LLM workflows for Caveman Cloud. A *workflow* is a job the code performs — "answer a support ticket", "build the nightly digest", "run the eval suite" — not a technology. Every gateway request can carry a workflow label; unlabeled traffic lands in one `unlabeled-workflow` bucket.

This changes code: **propose the table first, apply after user agrees.** Re-running on an already-labeled repo must change nothing (idempotent). Operator-invoked only. An `unlabeled-traffic` Cave Plan observation is review-only — no advisory file, proposal, or Draft PR. Don't infer telemetry selected a callsite or authorized an edit. Independently inventory the repo, present the table, wait for approval before changing code.

## Step 1 — Inventory

Walk repo from entry points, not imports: HTTP/RPC handlers calling an LLM (directly or through layers); scheduled jobs (cron, queue consumers, workers, GitHub Actions invoking LLM code); CLI commands/scripts (`scripts/`, `bin/`, package.json scripts); eval/test harnesses burning real tokens; distinct agents/chains (each LangGraph graph, crew, agent definition usually its own workflow). One workflow = one job a human would name. Ten callsites in same handler = one workflow; one shared `llm.ts` helper used by three jobs = three workflows (label at callers, never shared helper).

## Step 2 — Name them

Slug grammar (gateway enforces): lowercase `[a-z0-9_-]`, 1–96 chars. Name the job, not the tech. Good: `support-reply`, `nightly-digest`, `pr-review`, `eval-suite`, `onboarding-email`. Bad: `openai-calls` (tech), `main` (says nothing), `SupportReply` (invalid), `johns-test-3` (won't age). Names are forever-ish — renaming splits spend history. Purpose unclear? Derive slug from file name, mark `review` in table; don't invent a purpose.

## Step 3 — Propose, then apply

Present this table, ask to proceed:

```
| workflow | job | where | how it gets labeled |
| support-reply | answers inbound tickets | src/bot/reply.ts:41 | defaultHeaders on the reply client |
| nightly-digest | 02:00 summary job | jobs/digest.ts:12 | header on the digest client |
| eval-suite (review) | scripts/eval.ts:8 — purpose inferred from filename | scripts/eval.ts:8 | env override at invocation |
```

Wire each label with lightest mechanism at that callsite:
- **@caveman-ai/sdk / caveman_cloud SDK**: per-trace `workflow` option, or `defaultWorkflow` on client a single-job service constructs.
- **Raw provider SDKs** (OpenAI/Anthropic/LangChain/LiteLLM/Vercel): add `"x-cave-workflow": "<slug>"` to same `defaultHeaders` / `default_headers` / `extra_headers` block already carrying `x-cave-api-key`. Shared client used by several jobs → pass header per call (every SDK above accepts per-request header overrides), or give each job its own thin client.
- **Wrapped coding agents** (`caveman wrap`): `--workflow <slug>` flag or `CAVE_WORKFLOW=<slug>` env at invocation site (cron line, CI step).
- **Raw HTTP**: add `x-cave-workflow` header.

Label callers, keep diff minimal, match repo style. Callsite not routed through Caveman gateway? Don't label — list under "not wired" in report (labels only travel on gateway traffic; wiring is caveman-setup's job).

## Step 4 — Verify

Run whatever repo already uses to exercise one labeled path (test, dev script, one curl). Confirm request still succeeds (gateway rejects invalid label with 400 `cave_invalid_request_header` — fix slug if so). Labeled spend appears on dashboard at `/activity?tab=workflows` as each workflow next runs; scheduled jobs show up when schedule fires — say so in report, don't pretend they're live.

## Step 5 — Report

```
## Workflows labeled

| workflow | job | where |
| support-reply | answers inbound tickets | src/bot/reply.ts:41 |
| nightly-digest | 02:00 summary job | jobs/digest.ts:12 |

Verified: <labeled path actually exercised, and what you observed>
Lands at: <DASHBOARD>/activity?tab=workflows — each row appears as that workflow next runs. Anything still unlabeled shows as `unlabeled-workflow`.
Not wired (no gateway routing, so no label): <list or "none">
Marked review: <slugs whose purpose was inferred from filenames, or "none">
```

No LLM entry points at all: say exactly that, point at setup skill (`<docs origin>/docs/agent-setup.md`) instead of manufacturing a table.
