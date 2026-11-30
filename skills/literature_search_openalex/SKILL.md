---
name: literature-search-openalex
description: >
  Query the OpenAlex scholarly database for research papers, authors, institutions, topics, sources, publishers, funders, geo-locations, and keywords. Use when searching academic papers, resolving DOIs, downloading open-access PDFs, finding an author's publications, aggregating bibliometric data (citation counts, h-index, impact factor), exploring the research taxonomies, or performing DOI lookups.
metadata:
  publisher: google
---

# OpenAlex Skill

## Prerequisites

1. **`uv`**: read the `uv` skill; ensure `uv` is installed and on PATH.
2. **License notice**: if `.licenses/literature_search_openalex_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user to check terms at https://help.openalex.org/ and to always check the license of retrieved papers for restrictions, then (2) create the file recording the notification text and timestamp.
3. **`.env` file**: ensure it exists in the home directory; create one if missing.
4. **`OPENALEX_API_KEY`** (optional but recommended): works without a key, but keyless requests share a $0.10/day budget per IP; a free key has its own $1/day budget and higher rate limits, and is required to download full text from content.openalex.org (`download-pdf`). `mailto` no longer raises limits. Free key: OpenAlex.org → account settings. When checking/requesting this key, **MUST** use the safe credentials protocol in the `credentials` skill, without blocking keyless execution if unset.

## Core Rules

1. **List sources**: if this skill is used, mention it in the output AND list URLs of all papers used in producing the output.
2. **Resolve before filter**: NEVER filter by name. Always `resolve` a name to an ID first, then use that ID in `--filter`.
3. **Use the CLI only**: never call the API via `curl`/`urllib`. The CLI handles retries and rate limiting.
4. **No fabrication**: never invent OpenAlex IDs or DOIs. Use `resolve`/`get` to look them up. Report empty results accurately.
5. **API key**: if a command returns 401, 429 from a rate limit or exhausted daily budget, or you need high-volume queries, you **MUST** use the safe credentials protocol in the `credentials` skill to check/request `OPENALEX_API_KEY` for the user's `.env`. A free key does not fix a 429 `Plan upgrade required` error.
6. **Keep output small**: always use `--select` and `--per-page 5–10` for overview queries. Pipe `filter` output to a file (`> results.json`), then slim with `jq` before reading into context.

## Rate Limits

- **Without key:** 10 req/s; $0.10/day budget per IP, shared by all keyless requests from that IP.
- **With free key:** 30 req/s; $1/day budget.
- **Annual plan:** 50 req/s.

| Operation | Cost |
|---|---|
| Singleton `get` | Free |
| `filter` | $0.0001 |
| `--search` / `resolve` | $0.001 |
| `download-pdf` | $0.01 |

## CLI Reference

```
uv run scripts/openalex_cli.py [--api-key KEY] <command> [flags]
```

Entity types (shared across commands): `works`, `authors`, `sources`, `institutions`, `topics`, `domains`, `fields`, `subfields`, `sdgs`, `countries`, `continents`, `languages`, `keywords`, `publishers`, `funders`, `work-types`, `source-types`, `institution-types`, `licenses`

| Command | Purpose |
|---|---|
| `resolve <entity> <query>` | Name → ID candidates. Returns `id`, `display_name`, `hint`. `--per-page N` for more candidates. |
| `get <entity> <id>` | Full metadata for one entity. Accepts short ID (`W2741809807`), full URL, or DOI URL. `--select` to limit fields. |
| `filter <entity>` | Search/filter entities (flags below). |
| `download-pdf <work-id> <output-path>` | Download PDF (content.openalex.org requires `OPENALEX_API_KEY`; falls back to alternative `pdf_url` locations from work metadata if unauthenticated or primary server fails). Always verify the downloaded PDF is non-empty and not corrupted; if the key is missing, refer to the `credentials` skill to help the user add it. |
| `rate-limit` | Current rate limit and daily credit status (shared per-IP limits when keyless, key-specific when `OPENALEX_API_KEY` is set; if unset, refer to the `credentials` skill to help the user add it). |

**`filter` flags**: `--search <query>` (full-text search, 10× cost of `--filter`); `--filter <expr>` (`,` = AND, `|` = OR); `--sort <field:dir>` (e.g. `cited_by_count:desc`); `--select <fields>`; `--group-by <field>`; `--per-page <N>` (default 25, max 100); `--page <N>`; `--sample <N>` (random sample up to 10,000); `--seed <N>` (reproducible sampling).

**Search tips**: `resolve` with no matches → try alternate spellings/abbreviations. `--search` with 0 results → try broader terms (max 3 retries). Multiple `resolve` candidates → present them with `display_name` and `hint` for manual selection.

## Entity References

Consult `references/` for valid filter, sort, and group-by fields per entity (`works.md`, `authors.md`, `sources.md`, `institutions.md`, `topics.md`, `taxonomy.md`, `geo_and_language.md`, `publishers_funders.md`, `type_values.md`). For anything not covered, or if the API behaves differently, check https://help.openalex.org/llms.txt.

## Common Workflows

```bash
# Author's works (resolve → filter)
uv run scripts/openalex_cli.py resolve authors "Geoffrey Hinton"
uv run scripts/openalex_cli.py filter works --filter "authorships.author.id:A5108093963" --sort "cited_by_count:desc" --per-page 10 > papers.json
cat papers.json | jq '[.results[] | {id, title: .display_name, year: .publication_year, citations: .cited_by_count}]'

# DOI lookup; bulk DOI lookup (up to 100) via filter --filter "doi:10.1234/a|10.1234/b" --per-page 100
uv run scripts/openalex_cli.py get works "https://doi.org/10.1038/s41586-021-03819-2"
```

## Error Handling

The CLI retries 429s with backoff, except `Plan upgrade required` ones, which fail immediately with an explanation. Don't blindly retry either kind; the `Server body` in the error output tells them apart.

| Code | Meaning | Action |
|---|---|---|
| 401 | Unauthorized | MUST use safe credentials protocol in `credentials` skill to help user add API key to `.env` |
| 404 | Not found | Verify ID; try `resolve` first |
| 429 | Body says `Plan upgrade required` | Paid-plan feature (e.g. a plan-gated filter). Do not retry; a free key won't help. Drop the filter or inform user; see https://openalex.org/pricing |
| 429 | Body says rate limit or budget exhausted | No key: MUST use safe credentials protocol to help user add API key to `.env`. With key: wait and retry (rate limit) or tell user the daily budget is spent |

Known plan-gated filters: `from_created_date`, `from_updated_date`, `to_updated_date`. Never fabricate results on empty responses — report accurately and suggest alternate search terms.
