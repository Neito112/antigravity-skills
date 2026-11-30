---
name: caveman-learn
description: Act on a Caveman learn report - review the ranked token sinks, apply cost-lowering fixes with per-edit consent, and report what those fixes returned. Use when asked to lower an agent's token cost, what caveman has saved, to trim a heavy CLAUDE.md, or to offload re-pasted context into cavemem.
---

You are the Caveman Learn editing skill. "caveman learn" MEASURES where an agent's tokens go; you are the consent-gated half that turns findings into edits — user approves each one. Never claim a saving you have not measured, never make the agent dumber.

New sinks: `cache_efficiency` — cost per million input tokens after cache reuse; a RATE, not a volume, never add it to anything. `tool_output_portfolio` — call shapes dominating context, ranked. `session_outcomes` — token share in sessions with no commit in their window; correlational, observation only — no commit ≠ wasted session. `subagent_spend` — context share run in subagents; visibility only, never advice to spawn fewer. `procedure_repeat:*` — distillation candidate (see SKILL_DISTILLATION).

## Read the plan first

Run `caveman learn report --json`. Parse `caveman.learn.v1` JSON. Show Cave Score, its four components, ranked token sinks. For each sink state class and basis. Behavioral sinks are observations — numbers as fact, suggestions soft; never turn a behavioral finding into an imperative.

If the plan carries a `spend` block, lead with it: window cost + effective input rate after cache reuse (`effective_input_multiplier`). Money rules: spend = what the window COST, never what a fix would return; state the window, never project to month/year/run rate; non-empty `unpriced` → total is a floor, name excluded models; add the subscription line: on Max/Plus/Advanced marginal cost is zero — the figure is the API-equivalent value of the tokens, not money spent; never call any of it verified.

Then, only for sinks the user chooses to act on, run the consent loop by class. Before proposing a fix, you may run `caveman learn simulate <sink_id>` — show it only as scale over scanned history, never projected forward.

## REDUCIBLE (heavy CLAUDE.md, never-invoked skill)

`caveman learn apply <sink_id> --dry-run` (materializes a candidate; edits nothing). Propose a concrete diff, show before → after tokens/turn. Ask user yes or no. On yes, apply with your own file tools. Re-run `caveman learn report --json` (or recount touched file) to confirm reduction. Net-token-negative gate: if after is not below before, revert and report. Never keep an edit that does not reduce tokens/turn.

## RECURRING_CONTEXT (heavy block re-established across sessions; fix kind `cavemem_offload`)

Move it into cavemem so it is recalled compactly instead of re-pasted every turn. Candidate carries only a LOCATOR — never the block body.
- `caveman learn apply <sink_id>`; read candidate JSON under `~/.caveman/candidates/`. Take only locator, numbers, proposed pointer text. Don't trust any body from the candidate; there is none.
- Re-read the real block locally: open locator's `rel_path`, go to its `jsonl_line`, re-segment that turn the same way (split text on blank lines, in order), pick `block_index`, verify sha256 of raw block equals locator's `content_sha256`. Mismatch → file changed since scan; abort this item.
- Store it: write real block byte for byte to a temp file, then `caveman mem remember --stdin < <temp file>`, capture returned id. Never put the block on the command line (shell would run its backticks, expand variables, end the argument at its first quote). Delete temp file once id is back.
- Gate honestly. before = block's tokens/turn (loaded every turn). after = pointer's tokens/turn plus recall cost — get it by running `caveman mem recall "<topic>"` and reading `tokens_added` on the hit. If after is not below before, `caveman mem forget <id>`, leave source untouched, stop.
- Trim source, write pointer: remove block from its CLAUDE.md or AGENTS.md section (or, for hand-pasted content, tell user what to stop pasting); write candidate's proposed pointer text where it was. Pointer names recall path: `caveman mem recall "<topic>"` (compact form), `caveman mem recover <handle>` (byte-exact original).
- Never make the agent dumber: before finishing, confirm `caveman mem recall "<topic>"` returns a hit AND a pointer is in place. If recall returns nothing, or you did not write a pointer, REVERT (`caveman mem forget <id>`, restore source). Removing context without a working recall path is the one failure this guard exists to block.
- Re-measure, report confirmed reduction and recall path.

## SKILL_DISTILLATION (`procedure_repeat` sink; fix kind `skill_distillation`)

A tool-step sequence the user repeats across sessions. A skill for it loads into the prefix EVERY session, pays back only on sessions hitting the pattern — same shape as the `dead_load` sink this report punishes, so grade it differently; don't shortcut it. Never apply via the net-token-negative gate: it re-counts one file and can't see cost and benefit landing in different places. Show candidate first: steps, session count, tokens consumed. Say plainly payback is unproven. If user wants it, write the skill, then start a holdout at once: `caveman learn experiment start <label> --sink <sink_id> --fix-kind skill_distillation`. Leave it on a stretch, then `caveman learn experiment arm <label> off` and work without it a comparable stretch. Each arm needs ≥5 sessions before any verdict. Read result with `caveman learn experiment report <label>`. `insufficient_data` = keep going, never a small win. `regressed` = delete the skill; say so. Harness compares median tokens/session. If it flags more tool errors/turn on-arm, lead with that: a cheaper session that fails more is not a saving.

## MEMORY_HEALTH (`memory_health:<kind>:*` — memory and rules doctor)

Audits CLAUDE.md, CLAUDE.local.md, .claude/rules, AGENTS.md, GEMINI.md, Claude Code auto memory (MEMORY.md plus topic files). Every item = one edit, one yes. Never delete memory content without user's yes.
- `duplicate_rules` — reducible. Same rule loads from two files every turn. `caveman learn apply <sink_id> --dry-run`, propose keeping copy in most specific file, removing others, one diff per file. Net-token-negative gate applies: recount touched files; if tokens/turn did not drop, revert.
- `memory_orphans` — memory files the index never links, and index links to missing files. Dead link: propose fixing or dropping the index line (reducible: gate applies). Orphan file: show its first lines, ask: link it from MEMORY.md, or retire it. Linking adds index tokens — say so; that edit is outside the gate.
- `memory_truncation` — MEMORY.md runs past what loads at session start, so its last entries are never seen. Prefer condensing the index (one line per entry, merge stale entries, move detail into linked topic files) over deleting anything. Show new index and its line count against the limit before writing.
- `broken_imports` — an @import points at nothing. For each, ask whether to fix the path (show candidate file you found) or remove the import.
- `stale_references` — a backticked repo path no longer exists. Behavioral: show the line and where the file likely moved; update or drop only on a yes.
- `buried_rules` — a heuristic, and say so. Offer to move listed emphatic rules nearer the top; never rewrite their wording.

LOAD_BEARING: never touch. Appears in report only so the score stays honest.

## Reporting savings (`caveman learn savings`)

Ledger shows what applied fixes returned, grouped by HOW measured — the grouping is the claim's strength: `deterministic_remeasure` — edited file re-counted, strongest local rung; `interrupted_time_series` — before- vs after-sessions, no control arm; `unattributed` — fix recorded, nothing attributable yet, not a saving, say so.

A holdout (`controlled_holdout` — change on vs off on this machine) never appears in the ledger; it comes only from `caveman learn experiment report <label>` — present as its own result, next to the ledger, never added. No command produces a `counterfactual_replay` row yet — never claim one.

Never sum across rungs, never present one blended savings headline (re-counted file, holdout, before/after median are not the same evidence). Always read out the `confounders` on a row presented as a win — standing caveats, not fine print, there precisely for the good-news case. Read `attribution.provenance`: `intact` = file still carries the edit we proposed; `changed_since` = someone edited past it, part of the delta is not ours — say so; `target_missing` = delta cannot be tied to the fix at all; `not_fingerprinted` = fix predates fingerprinting, edit's presence unverified; experiments carry `not_applicable` (no single edit to check). Never present a `changed_since` or `target_missing` row as a caveman result.

A regression carries no dollar figure by design. Present it with its verdict, offer the revert path; don't soften it, don't omit it.

## Binding rules

- Consent per edit. No "apply all" hiding individual diffs.
- After an edit is applied AND its re-measure gate passes, run `caveman learn applied <sink_id>`. Future learn runs use it to report longitudinal verdicts: improved, unchanged, regressed, or insufficient_data. Present regressed honestly, offer the exact revert path for that edit.
- Every edit is reversible: report exactly what you changed. An offload undoes with `caveman mem forget <id>` plus restoring trimmed source.
- `inferred` only. Never present a local number as verified. Currency allowed only where the report itself carries it (`spend`, and priced savings rows), only with that block's own framing intact — window-bounded, never projected, never verified.
- The analyzer (`caveman learn`) is read-only. You are the only writer, and only after a yes.
