---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

# Writing Skills

**Writing skills IS Test-Driven Development applied to process documentation.** Personal skills live in your runtime's skills directory (`~/.claude/skills/` on Claude Code) — see [codex-tools.md](../using-superpowers/references/codex-tools.md) or [gemini-tools.md](../using-superpowers/references/gemini-tools.md) for the path on those runtimes. Codex, Copilot CLI, and Gemini CLI also recognize `~/.agents/skills/` as a cross-runtime alias.

You write test cases (pressure scenarios with subagents), watch them fail (baseline behavior), write the skill (documentation), watch tests pass (agents comply), and refactor (close loopholes).

**Core principle:** if you didn't watch an agent fail without the skill, you don't know if the skill teaches the right thing. **REQUIRED BACKGROUND:** you MUST understand superpowers:test-driven-development before using this skill — it defines the RED-GREEN-REFACTOR cycle this skill adapts to documentation. **Official guidance:** for Anthropic's skill authoring best practices, see references/anthropic-best-practices.md.

## What is a Skill?

A **skill** is a reference guide for proven techniques, patterns, or tools — it helps future agents find and apply effective approaches. **Skills are:** reusable techniques, patterns, tools, reference guides. **Skills are NOT:** narratives about how you solved a problem once.

## TDD Mapping for Skills

| TDD Concept | Skill Creation |
|-------------|----------------|
| Test case | Pressure scenario with subagent |
| Production code | Skill document (SKILL.md) |
| Test fails (RED) | Agent violates rule without skill (baseline) |
| Test passes (GREEN) | Agent complies with skill present |
| Refactor | Close loopholes while maintaining compliance |
| Write test first | Run baseline scenario BEFORE writing skill |
| Watch it fail | Document exact rationalizations agent uses |
| Minimal code | Write skill addressing those specific violations |
| Watch it pass | Verify agent now complies |
| Refactor cycle | Find new rationalizations → plug → re-verify |

The entire skill creation process follows RED-GREEN-REFACTOR.

## When to Create a Skill

**Create when:** the technique wasn't intuitively obvious to you; you'd reference it again across projects; the pattern applies broadly (not project-specific); others would benefit. **Don't create for:** one-off solutions; standard practices well-documented elsewhere; project-specific conventions (put in your instructions file); mechanical constraints (if enforceable with regex/validation, automate it — save documentation for judgment calls).

## Skill Types

- **Technique:** concrete method with steps (condition-based-waiting, root-cause-tracing).
- **Pattern:** way of thinking (flatten-with-flags, test-invariants).
- **Reference:** API docs, syntax guides, tool documentation (office docs).

## Directory Structure

```
skills/
  skill-name/
    SKILL.md              # Main reference (required)
    supporting-file.*     # Only if needed
```

**Flat namespace** — all skills in one searchable namespace. **Separate files for:** heavy reference (100+ lines) — API docs, comprehensive syntax; reusable tools — scripts, utilities, templates. **Keep inline:** principles and concepts; code patterns (< 50 lines); everything else.

## Writing SKILL.md

A skill's `description` says only when to use it: triggering conditions and symptoms, starting with "Use when...". It never summarizes the skill's workflow, because an agent that reads a workflow summary follows it instead of reading the skill. When you write or change a skill's frontmatter, name or description, or need to cut its size, read [references/discovery.md](references/discovery.md): SKILL.md template, description and keyword guidance, naming, token budgets, cross-referencing other skills.

## Flowcharts

When you add or change a flowchart in a skill, read [references/flowcharts.md](references/flowcharts.md) first: when a flowchart earns its place, graphviz conventions, how to render one.

## Code Examples

**One excellent example beats many mediocre ones.** Most relevant language: testing techniques → TypeScript/JavaScript; system debugging → Shell/Python; data processing → Python. **Good example:** complete and runnable; well-commented explaining WHY; from a real scenario; shows the pattern clearly; ready to adapt (not a generic template). **Don't:** implement in 5+ languages; create fill-in-the-blank templates; write contrived examples. You're good at porting — one great example is enough.

## File Organization

- **Self-contained** (`defense-in-depth/ SKILL.md`, everything inline): all content fits, no heavy reference needed.
- **With reusable tool** (`condition-based-waiting/ SKILL.md` + `example.ts`): the tool is reusable code, not just narrative.
- **With heavy reference** (`pptx/ SKILL.md` + `pptxgenjs.md` + `ooxml.md` + `scripts/`): reference material too large for inline.

Invoke bundled scripts through their interpreter in the prose (`bash scripts/tool.sh`, `node scripts/tool.js`), never by bare path: some harness plugin packagers strip executable bits, and a bare `scripts/tool.sh` fails there with `Permission denied`.

## The Iron Law (Same as TDD)

```
NO SKILL WITHOUT A FAILING TEST FIRST
```

Applies to NEW skills AND EDITS to existing skills. Write a skill before testing? Delete it. Start over. Edit a skill without testing? Same violation. **No exceptions:** not for "simple additions"; not for "just adding a section"; not for "documentation updates"; don't keep untested changes as "reference"; don't "adapt" while running tests; delete means delete. Superpowers:test-driven-development explains why this matters; same principles apply to documentation.

## Testing All Skill Types

| Type | Test with | Success criteria |
|------|-----------|------------------|
| **Discipline-enforcing** (rules/requirements: TDD, verification-before-completion, designing-before-coding) | Academic questions (do they understand the rules?); pressure scenarios (comply under stress?); multiple pressures combined (time + sunk cost + exhaustion); identify rationalizations, add explicit counters | Agent follows the rule under maximum pressure |
| **Technique** (how-to guides: condition-based-waiting, root-cause-tracing, defensive-programming) | Application scenarios (apply the technique correctly?); variation scenarios (edge cases?); missing-information tests (gaps in instructions?) | Agent successfully applies the technique to a new scenario |
| **Pattern** (mental models: reducing-complexity, information-hiding) | Recognition scenarios (recognize when the pattern applies?); application scenarios (use the mental model?); counter-examples (know when NOT to apply?) | Agent correctly identifies when/how to apply the pattern |
| **Reference** (documentation/APIs) | Retrieval scenarios (find the right information?); application scenarios (use what they found correctly?); gap testing (common use cases covered?) | Agent finds and correctly applies the reference information |

## Common Rationalizations for Skipping Testing

| Excuse | Reality |
|--------|---------|
| "Skill is obviously clear" | Clear to you ≠ clear to other agents. Test it. |
| "It's just a reference" | References can have gaps, unclear sections. Test retrieval. |
| "Testing is overkill" | Untested skills have issues. Always. 15 min testing saves hours. |
| "I'll test if problems emerge" | Problems = agents can't use the skill. Test BEFORE deploying. |
| "Too tedious to test" | Testing is less tedious than debugging a bad skill in production. |
| "I'm confident it's good" | Overconfidence guarantees issues. Test anyway. |
| "Academic review is enough" | Reading ≠ using. Test application scenarios. |
| "No time to test" | Deploying an untested skill wastes more time fixing it later. |

**All of these mean: test before deploying. No exceptions.**

## Match the Form to the Failure

Before writing guidance, classify the baseline failure. The form that bulletproofs one failure type measurably backfires on another.

| Baseline failure | Right form | Wrong form |
|---|---|---|
| Skips/violates a rule under pressure (knows better, does it anyway) | Prohibition + rationalization table + red flags (see references/bulletproofing.md) | Soft guidance ("prefer...", "consider...") |
| Complies, but output has the wrong shape (bloated prompt, buried verdict, restated spec) | Positive recipe or contract: state what the output IS — its parts, in order | Prohibition list ("don't restate", "never narrate") |
| Omits a required element from something they already produce | Structural: REQUIRED field or slot in the template they fill in | Prose reminders near the template |
| Behavior should depend on a condition | Conditional keyed to an observable predicate ("if the brief exists, reference it") | Unconditional rule + exemption clauses |

**Why prohibitions backfire on shaping problems:** under a competing incentive ("make the prompt self-contained"), agents negotiate with "don't X". In head-to-head wording tests on dispatch-prompt guidance, the prohibition arm produced clearly more of the unwanted content than the recipe arm (fully separated distributions), and trended worse than even the no-guidance control — micro-test your own case rather than assuming, but never reach for the prohibition by default. A recipe leaves nothing to negotiate: the output matches the stated shape or it doesn't.

**Rules for whichever form you pick:** **No nuance clauses.** "Don't X unless it matters" reopens the negotiation — appending a single nuance clause to a winning recipe degraded it from consistent to noisy in the same wording tests. Express a real exception as its own conditional on an observable predicate. **Exemption clauses don't scope.** "This limit doesn't apply to code blocks" still suppresses code blocks. If part of the output must be exempt, restructure so the rule can't reach it.

## Bulletproofing Against Rationalization

When the baseline failure is a discipline failure, read [references/bulletproofing.md](references/bulletproofing.md) before you write the guidance: closing loopholes, the spirit-vs-letter line, the rationalization table, and the red-flags list.

## RED-GREEN-REFACTOR for Skills

- **RED: write failing test (baseline).** Run a pressure scenario with a subagent WITHOUT the skill. Document exact behavior: what choices did they make? What rationalizations did they use (verbatim)? Which pressures triggered violations? This is "watch the test fail" — you must see what agents naturally do before writing the skill.
- **GREEN: write minimal skill.** Write a skill that addresses those specific rationalizations. Don't add extra content for hypothetical cases. Run the same scenarios WITH the skill. The agent should now comply.
- **REFACTOR: close loopholes.** Agent found a new rationalization? Add an explicit counter. Re-test until bulletproof.
- **Micro-test wording before full scenarios.** Full pressure-scenario runs are the final gate, but slow and expensive per iteration. Verify the wording first: (1) one fresh-context sample per call — a raw API call, or a single-shot subagent if you don't have API access. System prompt = the realistic context the guidance will live in (the full skill or prompt template, not the guidance in isolation); user message = a task that tempts the failure. (2) Always include a no-guidance control. If the control doesn't exhibit the failure, there is nothing to fix — stop, don't author the guidance. (3) 5+ reps per variant. Single samples lie. (4) Manually read every flagged match. Template echoes and quoted counter-examples masquerade as hits; automated counts alone overstate both failure and success. (5) Variance is a metric. When guidance lands, reps converge on the same shape. Five different interpretations across five reps means the wording isn't binding — tighten the form before adding words.

Micro-tests verify wording; they do not replace pressure scenarios for discipline skills. **Testing methodology:** see [references/testing-skills-with-subagents.md](references/testing-skills-with-subagents.md): how to write pressure scenarios, pressure types (time, sunk cost, authority, exhaustion), plugging holes systematically, meta-testing techniques.

## Anti-Patterns

- ❌ **Narrative example** ("In session 2025-10-03, we found empty projectDir caused...") — too specific, not reusable.
- ❌ **Multi-language dilution** (example-js.js, example-py.py, example-go.go) — mediocre quality, maintenance burden.
- ❌ **Code in flowcharts** (```dot step1 [label="import fs"]```) — can't copy-paste, hard to read.
- ❌ **Generic labels** (helper1, helper2, step3, pattern4) — labels should have semantic meaning.

## STOP: Before Moving to Next Skill

**After writing ANY skill, you MUST STOP and complete the deployment process. Do NOT:** create multiple skills in batch without testing each; move to the next skill before the current one is verified; skip testing because "batching is more efficient". **The deployment checklist below is MANDATORY for EACH skill.** Deploying untested skills = deploying untested code — a violation of quality standards.

## Skill Creation Checklist (TDD Adapted)

**IMPORTANT: create a todo for EACH checklist item below.**

**RED — write failing test:** create pressure scenarios (3+ combined pressures for discipline skills); run scenarios WITHOUT the skill — document baseline behavior verbatim; identify patterns in rationalizations/failures.

**GREEN — write minimal skill:** name uses only letters, numbers, hyphens (no parentheses/special chars); YAML frontmatter with required `name` and `description` fields (max 1024 chars; see [spec](https://agentskills.io/specification)); description starts with "Use when..." and includes specific triggers/symptoms; description written in third person; keywords throughout for search (errors, symptoms, tools); clear overview with core principle; address specific baseline failures identified in RED; guidance form matches the failure type (see Match the Form to the Failure); for behavior-shaping guidance: wording micro-tested against a no-guidance control (5+ reps, every flagged match read manually) — N/A for pure reference skills; code inline OR linked to a separate file; one excellent example (not multi-language); run scenarios WITH the skill — verify agents now comply.

**REFACTOR — close loopholes:** identify NEW rationalizations from testing; add explicit counters (if discipline skill); build the rationalization table from all test iterations; create a red-flags list; re-test until bulletproof.

**Quality checks:** small flowchart only if the decision is non-obvious; quick reference table; common mistakes section; no narrative storytelling; supporting files only for tools or heavy reference.

**Deployment:** commit the skill to git and push to your fork (if configured); consider contributing back via PR (if broadly useful).

## Discovery Workflow

How future agents find your skill: (1) encounters a problem ("tests are flaky"); (2) searches skills (greps descriptions, browses categories); (3) finds the SKILL (description matches); (4) scans the overview (is this relevant?); (5) reads patterns (quick reference table); (6) loads the example (only when implementing). **Optimize for this flow** — put searchable terms early and often.
