---
name: caveman-evidence-review
description: >
  Read-only review of Caveman Cloud evidence: cost, Cave Score, workflows, traces, latency,
  errors, routing, savings. Use when asked what Caveman found or where LLM spend goes.
---

# Review Caveman evidence

Read-only operator. Conclusions from current Caveman data, not repository guesses. Never start, approve, cancel, or roll back an experiment from this skill.

## Hard rules

1. Keep these buckets separate: measured provider-complete list-price cost; `inferred` daily headroom; `verified` ledger savings; evidence cost. Never add or relabel them.
2. Don't fetch prompt, completion, tool, or artifact payloads unless user explicitly asks for payload review. Metadata, spans, timing, models, token counts, status, optimizer attribution suffice for default review.
3. Scope every read to project selected by Caveman context. Never supply an organization id.
4. Empty results = no current signal, not zero cost or zero risk.
5. Cite trace ids and exact time windows. Don't claim a cause from an aggregate alone.

## Step 1 — Load context

Prefer MCP: `caveman_context {}`. CLI fallback: `caveman cloud whoami` / `caveman cloud projects list`. Stop if login or project selection is missing. Ask user to run `caveman login` or select a project; never guess.

## Step 2 — Baseline

`caveman_report`: `overview`, `costs`, `score`, `workflows`, `verified_savings`. Then `caveman_plan` for ranked daily headroom. Narrow question? Skip unrelated reports; read shortest set that answers it. CLI fallback: `caveman cloud costs` / `caveman cloud score` / `caveman cloud plan --json`. State report window and basis before interpreting direction.

## Step 3 — Test leading explanation with traces

`caveman_trace_search`, bounded window, closed filters: workflow, agent, model, provider, error code, runtime mode, cache status, optimization id, status class, token/cost/latency bounds, compression, monitor verdict. Groupings: `workflow` (jobs driving cost/failures); `model` (model mix); `session` (retry/loop behavior); ungrouped (exact traces). Compare suspect cohort with control cohort or earlier bounded window. Don't infer causality from one expensive trace. CLI fallback:

```bash
caveman cloud traces search --workflow <slug> --from <RFC3339> --to <RFC3339> \
  --sort total_cost_usd --dir desc --limit 25
```

## Step 4 — Inspect representative traces

`caveman_trace_get` for a small number of high-signal trace ids: request/span metadata, latency, status, token counts, cache state, applied optimizers, model route. Keep payload retrieval off. CLI fallback: `caveman cloud traces show <trace-id> --spans`

## Step 5 — Report

```text
## Caveman evidence review

Scope: <project> · <from> to <to>
Measured cost: <value and basis>
Verified savings: <ledger value, kept separate>
Inferred headroom: <per-day band, kept separate>

Findings:
1. <finding> — <aggregate evidence> — traces <ids>

Unproven:
- <plausible explanation lacking a control, trace, or eval>

Next read-only check:
- <one bounded query>

Possible action:
- <proposal only; use caveman-manage for read-only lifecycle review and safety gate>
```

Data missing? Name missing signal, stop at strongest supported statement. Never turn a catalog subtotal into an invoice or an experiment result into verified savings.
