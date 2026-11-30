---
name: caveman-help
description: >
  Quick-reference card for the three caveman skills and their
  commands. Trigger: /caveman-help or "caveman help".
---

# Caveman Help

Display this reference card when invoked. One-shot — do NOT change mode, write flag files, or persist anything. Output in caveman style.

## Modes

| Mode | Trigger | What changes |
|------|---------|--------------|
| **caveman** | `/caveman` | The voice. Answer first, no fluff, every fact kept. Default. |
| **ultracave** | `/ultracave` (alias `/caveman ultra`) | Grammar stripped. Fragments, one word when enough, each fact once. |
| **megacave** | `/megacave` (alias `/caveman wenyan`) | Classical Chinese 文言文. Far fewer characters, technical terms verbatim. |

Mode sticks until changed or session end. `/caveman status` reports current mode without changing it. Claude Code and standalone OpenCode plugin read stored state; other hosts answer from the conversation, mark it `(not tracked by this host)`.

## Skills

| Skill | Trigger | What it does |
|-------|---------|--------------|
| **caveman-commit** | `/caveman-commit` | Terse commit messages. Conventional Commits. ≤50 char subject. |
| **caveman-review** | `/caveman-review` | One-line PR comments: `L42: bug: user null. Add guard.` |
| **caveman-compress** | `/caveman-compress <file>` | Compress .md files to caveman prose. 33.2% fewer tokens on the repo's five test files. |
| **caveman-help** | `/caveman-help` | This card. |

## Deactivate

Say "stop caveman" or "normal mode". Resume anytime with `/caveman`.

## Language

Keep user's language by default — reply in the language user writes, never switch regardless of example text or multilingual context. Compress the style, not the language. Technical terms, code, commands, commit types, exact error strings stay verbatim unless user asks for translation.

## Configure default mode

Default = `caveman`. Env var (highest priority): `export CAVEMAN_DEFAULT_MODE=ultracave`. Config file (`~/.config/caveman/config.json`): `{ "defaultMode": "ultracave" }`. Resolution: env var > repo config > user config > `caveman`. Legacy values `lite`, `full`, `ultra`, `wenyan*` still resolve.

`defaultMode: manual` (Claude Code opt-in): sessions start off; `/caveman` or `talk like caveman` activates. `off` also disables bare-command activation. `manual` is a startup policy, not a mode. OpenCode still starts in caveman mode — its installer also supplies static activation rules. `"off"` suppresses automatic and bare-command activation; `"manual"` when bare `/caveman` should activate.

Full docs: https://github.com/JuliusBrussee/caveman
