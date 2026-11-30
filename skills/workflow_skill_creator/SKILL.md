---
name: workflow-skill-creator
description: >
  Distills a completed user workflow or interaction into a reusable agent skill. Use when the user asks to turn their workflow, interaction, or multi-step process into a skill, or when they say "make this a skill", "create a skill from what we just did", "package this workflow" or similar. Do not use for creating skills from scratch without an existing workflow (use a generic skill-creator for that).
metadata:
  publisher: google
---

# Workflow-to-Skill Distiller

Turns a **completed** workflow into a reusable agent skill — extracts patterns from an interaction that **already happened** and packages them.

> [!CAUTION] **You MUST complete Phase 1 (Brainstorming) before writing any code or SKILL.md content.** Skipping it produces skills that are too rigid or too vague. The brainstorming conversation is the most important part.

## Phase 1: Brainstorming (MANDATORY)

Iterative back-and-forth. Do NOT ask all questions at once — 2–3 relevant questions per round from the bank below; refine understanding, ask follow-ups.

**Round 1 — Understand the workflow.** Summarize what you observed, then ask: (1) "Here's my understanding: [summary]. Is this accurate? What would you change?" (2) "What are the expected inputs and outputs?" (3) "How often will you run this — recurring or one-off?"

**Round 2 — Flexibility and error handling.** Per step, determine rigidity: (1) "For [step X], if the primary approach fails (e.g. API down, no results), should the agent: (a) ask you, (b) try alternatives automatically, or (c) fail loudly?" (2) "Any steps where the exact method matters (e.g. must use a specific database) vs. any reasonable approach is fine?" (3) "Should edge cases be handled silently or surfaced to the user?"

**Round 3 — Dependencies and resources.** First check which installed skills overlap the workflow; if an existing science-bundle skill covers a step, the new skill **MUST** reference it — never offer a self-contained option. Then ask: (1) "The workflow uses functionality covered by [skill X, Y]. The new skill will reference these rather than reimplementing them. Any other tools/skills to incorporate?" (2) "Any API rate limits for services used that aren't already covered by an existing skill?" (3) "Any files with important scientific context (API docs, reference papers, example datasets, domain notes)? Share them and I will incorporate them into the reference materials."

**Round 4 — Scope and shape.** (1) "Our workflow covered [X, Y, Z]. Distill all of these, or add/leave out anything?" (2) Does it need code? Any step calling an API, processing data, reading/writing files, or computing results **needs code** — default to the CLI pattern; text-only only when every step is purely reasoning/coordination/protocol. Confirm in plain language: code — "Some steps involve [fetching data / processing files / computing results], so I'll create a helper script with simple commands like `search`, `fetch`, `analyze` — you won't need to write code. Does that sound right?"; no code — "This is entirely about following steps and using existing tools — no new code is needed. I'll write it as clear instructions. Does that sound right?" (3) If a helper script is planned: "I'm thinking the script should have these commands: [plain-English commands, e.g. 'search for proteins', 'fetch results', 'compare sequences']. What would you add or change?" (4) "What should the skill be called? Proposed name: `[suggestion]`."

**Round 5 — Testing (optional).** "Can you provide a sample query and expected answer to verify the skill? E.g. 'If I ask [question], the skill should produce [answer].' Optional, but helps validation."

**Completion criteria** — ready for Phase 2 only when you can confidently answer ALL: workflow purpose/scope; inputs/outputs; strict vs. flexible steps; existing skills to reference; new scripts needed (if any); rate limits; error handling per step; does it need code (yes → CLI pattern, no → instruction-only); install location (local, global, custom path); sample query/answer for validation (if provided).

## Phase 2: Skill Design

Produce a **design document** (artifact / implementation plan) for user approval. It must include: (1) skill name and description (YAML frontmatter rules: name ≤64 chars, lowercase + hyphens; description ≤1024 chars); (2) directory structure with all planned files and the **install location** (local, global, or custom — see Rule 7); (3) existing skills referenced, with rationale each; (4) new scripts (if any) with proposed subcommands and arguments; (5) rate-limiting strategy for APIs not covered by existing skills; (6) error-handling strategy per step. **Wait for explicit user approval before Phase 3.**

## Phase 3: Implementation

**Guiding principles**: use `uv run`, never `python`/`python3`. Prefer stdlib (`urllib` preferred); avoid libraries needing extra installation. Rate limits must be documented and respected in code — prefer **file-lock–based rate limiting** so concurrent sub-agents sharing a machine collectively respect the limit (see other Science Skills for the canonical cross-process-safe implementation). Skill output must be <500 lines or redirected to a file; process long output files programmatically. Hyphens recommended for skill name and YAML `name:`.

**Rule 1 — Reuse existing skills.** When the workflow uses functionality covered by an existing installed skill, the new SKILL.md **MUST** reference it by name, not reimplement it. Include a **Dependencies** section listing required skills with a brief rationale each.

**Rule 2 — Rate limiting for new APIs.** For any API interaction **not** covered by an existing skill, the generated CLI **MUST** implement rate limiting. First **look up the API's official rate-limit guidelines** (user-provided docs, then the API's public docs); if none is found, **default to 1 request per second**. Pattern is built into `references/cli_script_template.py` (`RateLimitError` class, API client's `_request` method). Requirements: `time.monotonic()` for timing (not `time.time()`); delay from documented limits; exponential backoff on transient errors (5xx); dedicated `RateLimitError` on HTTP 429; log retries to stderr; include URL + rate-limit value in errors; on non-retriable errors (400, 403, 404), include the response body in the error message, not just the status code (bodies carry actionable details, e.g. "Invalid parameter").

**Rule 3 — CLI script pattern (default when code is needed).** If **any** step involves API calls, data processing, file I/O, computation, or other programmatic work, produce a multi-command CLI script using `argparse` with subcommands, following `references/cli_script_template.py`. Requirements: each major step becomes a subcommand; all subcommands accept `--output`; `json.dump` with `indent=2` for JSON; print a success message with the output file path; exit code 1 on errors; make arguments like `--limit` **required** (no silent defaults) so the agent states the value explicitly instead of assuming a silent cap retrieved "all" results.

**Rule 4 — Default to file output.** All scripts/workflows **MUST** write output to files, not stdout. Stdout holds only short status messages (e.g. "Success! Data written to: results.json"). API responses can be very large and truncate in terminal output; file output is token-efficient — the agent reads only needed fields using `jq` or Python one-liners; large stdout wastes context.

**Rule 5 — Instruction-only pattern (only when no code is needed).** Use **only** when the workflow requires **zero** programmatic work — every step is purely orchestration, reasoning, multi-skill coordination, or following a written protocol. If any step needs code, use the CLI pattern (Rule 3). Produce a SKILL.md with a structured workflow section:

```markdown
## Workflow
### 1. Step Name
- What to do; which skill to use and how
### 2. Next Step
...
```

**Rule 6 — SKILL.md structure.** Every generated SKILL.md must follow:

```markdown
---
name: {skill-name}
description: >-
  {description}
---
# {Skill Title}
## Overview
{Brief description.}
## Dependencies
{Required skills, if any.}
## Quick Start
{Minimal example.}
## Utility Scripts (if CLI-based)
{Each subcommand with examples.}
## Workflow (if instruction-only)
{Numbered steps.}
## Rate Limiting (if applicable)
{Rate limits and enforcement.}
## Common Mistakes
{2-3 common pitfalls.}
```

**Rule 7 — Skill placement.** Install **locally** (project-specific, per-workspace) or **globally** (across all projects). Ask the user: local, global, or custom path. Paths by agent CLI (local relative to project root):

| CLI | Local | Global |
|---|---|---|
| Claude Code | `.claude/skills/` | `~/.claude/skills/` |
| Codex | `.agents/skills/` | `~/.agents/skills/` |
| Antigravity 2.0 | `.agents/skills/` | `~/.gemini/config/skills/` |
| Gemini CLI | `.gemini/skills/` | `~/.gemini/skills/` |
| OpenCode | `.opencode/skills/` | `~/.config/opencode/skills/` |

For other CLIs, find out local and global skill paths yourself.

## Phase 4: Validation

1. **Test manually** by invoking the agent with a natural-language prompt that should trigger the new skill.
2. **If a sample query/answer was provided** during brainstorming, run it through the skill and verify the output matches expectations.
