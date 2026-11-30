---
name: caveman-compress
description: >
  Compress a memory file such as CLAUDE.md or a todo list into caveman format to save input tokens, keeping
  a readable backup. Sends the file's text to the configured model provider. Trigger: /caveman-compress.
---

# Caveman Compress

> **Data leaves the machine.** Compression sends the file's full text to the model provider `scripts/compress.py` is configured for: `claude` CLI, Anthropic API, `codex` CLI, `opencode`, or an OpenAI-compatible endpoint. Files whose names look like secrets (`.env`, `credentials`, `secrets`, `.netrc`, …) are refused before reading; a file whose text holds a credential (private key block, cloud/Git-host/model API token) is refused before sending. Don't compress a file the provider shouldn't see.

Compress natural-language files (CLAUDE.md, todos, preferences) into caveman-speak to reduce input tokens. Compressed version overwrites original. Backup `<filename>.original.md` lives NOT beside source but in out-of-tree data dir (`$XDG_DATA_HOME/caveman-compress/backups/<parent-dir-name>/`, `%LOCALAPPDATA%\caveman-compress\backups\<parent-dir-name>\` on Windows) so skill auto-loaders don't re-ingest it.

## Trigger

`/caveman-compress <filepath>` or when user asks to compress a memory file. **Requires an explicit filepath.** User pastes raw text instead? Do NOT improvise inline compression — ask for the filepath, or offer to save pasted text to a file first. Never let reasoning/commentary about the request leak into the saved file.

## Process

Scripts in `scripts/` (adjacent to this SKILL.md); if path not immediately available, search for `scripts/__main__.py` next to this SKILL.md. From the directory containing this SKILL.md, run: `python3 -m scripts <absolute_filepath>`. CLI: detects file type (no tokens); calls configured provider to compress; validates output (no tokens); on errors, cherry-pick fix with same provider (targeted fixes only, no recompression); retries up to 2 times; still failing → report error, leave original untouched. Return result to user.

## Rules

**Remove:** articles (a, an, the); filler (just, really, basically, actually, simply, essentially, generally); pleasantries ("sure", "certainly", "of course", "happy to", "I'd recommend"); hedging ("it might be worth", "you could consider", "it would be good to"); redundant phrasing ("in order to" → "to", "make sure to" → "ensure", "the reason is because" → "because"); connective fluff ("however", "furthermore", "additionally", "in addition").

**Preserve EXACTLY (never modify):** code blocks (fenced ``` and indented); inline code; URLs/links; file paths; commands; technical terms (library/API/protocol/algorithm names); proper nouns; dates, versions, numbers; env vars (`$HOME`, `NODE_ENV`).

**Preserve structure:** all markdown headings (exact heading text, compress body below); bullet hierarchy/nesting; numbered lists; tables (compress cell text, keep structure); frontmatter/YAML headers.

**Compress:** short synonyms ("big" not "extensive", "fix" not "implement a solution for", "use" not "utilize"); fragments OK ("Run tests before commit"); drop "you should"/"make sure to"/"remember to" — state the action; merge redundant bullets; keep one example where several show same pattern.

**CRITICAL:** anything inside ``` ... ``` copied EXACTLY — no comment removal, spacing change, reordering, command shortening, simplification. Inline code preserved EXACTLY. Code blocks are read-only regions: compress only text outside them; don't merge sections around code.

## Boundaries

ONLY compress natural-language files (.md, .txt, .typ, .typst, .tex, extensionless). NEVER modify: .py, .js, .ts, .json, .yaml, .yml, .toml, .env, .lock, .css, .html, .xml, .sql, .sh. Mixed content (prose + code): compress ONLY prose. Unsure code vs prose? Leave unchanged. Original backed up as FILE.original.md before overwriting — in out-of-tree backup data dir (see above), not beside source. Never compress FILE.original.md.
