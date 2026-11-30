---
name: pubmed-database
description: >-
  Search PubMed for scientific literature, including published clinical trials. Fetch abstracts and full text. Link published research to biological databases (gene, protein, nucleotide, PubChem) to discover associations between papers and specific compounds or genes. Verify medical spelling, match raw citations, and cache result sets for bulk processing. Interfaces NCBI E-utilities and PMC BioC APIs.
metadata:
  publisher: google
---

# PubMed API

## Prerequisites

1. **`uv`**: read the `uv` skill; ensure `uv` is installed and on PATH.
2. **License notice**: if `.licenses/pubmed_database_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user to check terms at https://pubmed.ncbi.nlm.nih.gov/disclaimer/ and https://www.ncbi.nlm.nih.gov/home/about/policies/ and to always check the license of retrieved papers for restrictions, then (2) create the file recording the notification text and timestamp.
3. **`.env` file**: ensure it exists in the home directory; create one if missing.
4. **`NCBI_API_KEY`** (optional): raises the NCBI E-utilities rate limit from 3 to 10 requests/second. Works without it, but a key is recommended for many queries or on a 429 error. Free registration: https://www.ncbi.nlm.nih.gov/account/settings/. You **MUST** use the safe credentials protocol in the `credentials` skill to check/request this key if this skill looks relevant.
5. **`USER_EMAIL`** (optional): identifies the caller to NCBI (recommended by their Terms of Use). You **MUST** use the safe credentials protocol in the `credentials` skill to check/request it if this skill looks relevant.

CLI access to NCBI PubMed and PubMed Central APIs via `scripts/pubmed_api.py` — one CLI, 10 functions (search, fetch, linking, full text, spelling, discovery, citation matching, caching).

## Core Rules

- **API use**: always use the wrapper `scripts/pubmed_api.py`, which manages rate limits automatically and prevents API abuse. Setting `NCBI_API_KEY` raises the rate limit from 3 to 10 req/s. Querying the API any other way (e.g. `curl`, `wget`, hand-written code) is strictly forbidden.
- **JSON processing**: use `jq` to filter/transform JSON output (or Python equivalents if `jq` is unavailable) to prevent hallucinations and context overflow.
- **Temporary files**: to avoid polluting the working directory, use a temporary directory inside the current directory. When running multiple agents/tasks in parallel, each uses a unique subdirectory name (e.g. `tmp_$TASK_ID/`) to avoid collisions.
- If this skill is used, mention it in the output AND list the URLs of all papers used in producing the output.

## Files

`SKILL.md` (this file); `scripts/pubmed_api.py` (CLI); `references/` (`advanced-linking.md`, `advanced-search.md`, `bulk-workflows.md`, `citation-matching.md`, `cross-database-linking.md`, `fetch-and-resolve.md`, `search-and-discovery.md`, `utilities.md`).

## CLI Usage

```bash
uv run scripts/pubmed_api.py <output_file> <function_name> <required_args> [--flag value ...]
```

- **Positional arguments**: list arguments are comma-separated strings without spaces (e.g. `"35113657,31234568"`). Optional arguments as `--flag value`.
- **Output**: on success JSON is written to `output_file`. On error the process exits non-zero and no output file is written.

```bash
uv run scripts/pubmed_api.py ./search_results.json search_pubmed "BRCA1" --max_results 5
cat ./search_results.json | jq '.[]' -r
uv run scripts/pubmed_api.py ./abstracts.json fetch_article_abstracts "35113657"
cat ./abstracts.json | jq '.[0].title' -r
```

## Essential Recipes (jq)

```bash
cat ./search_results.json | jq -r 'join(",")'   # join PMIDs for the next call
cat ./abstracts.json | jq '[.[] | {pmid, title, snippet: (.abstract // "")[:500]}]'   # slim abstracts
cat ./abstracts.json | jq '[.[] | select((.title // "") | contains("Review"))]'   # filter by keyword (null-safe)
```

## Context Management & Accuracy (>10 abstracts)

- **Filter early**: `jq`-verify keywords in abstracts *before* reading full JSON into context.
- **Slimming**: extract only `title` + `abstract` unless instructed otherwise; author lists/metadata add noise.
- **Bulk (N > 10)**: never fetch/process IDs one-by-one — fetch all in a **single turn**, slim via shell pipelines first (prevents turn exhaustion/context overflow).
- **Grounding**: never supply specific identifiers (PMIDs, CIDs, Gene IDs) from internal knowledge when no results are found; report the tool's output accurately.
- **Search termination**: for papers that may not exist, limit to 3–5 high-quality, varied queries; if none match, conclude no papers meet the criteria rather than iterating — unless explicitly instructed to be thorough.

## Functions

> **⚠️ MANDATORY**: you **MUST** read the linked reference file for a function group **before calling any function** in that group. The tables below describe only *what* each function does — not *how* to call it. Argument names, order, flags, and output schemas are **only** in the reference files. **Do NOT guess or infer arguments from function names.**

| Group (reference) | Functions |
|---|---|
| Search ([search-and-discovery.md](references/search-and-discovery.md)) | `search_pubmed` — PMIDs for a free-text/structured NCBI query; `global_database_discovery` — record counts for a query across every NCBI database |
| Fetch & Resolve ([fetch-and-resolve.md](references/fetch-and-resolve.md)) | `fetch_article_abstracts` — metadata/abstracts for a batch of PMIDs; `get_full_text_pmc` — open-access full text from PMC; `fetch_database_summary` — opaque UIDs from any NCBI database → human-readable metadata |
| Cross-Database Linking ([cross-database-linking.md](references/cross-database-linking.md)) | `find_linked_biological_data` — records in other NCBI databases linked to a source record; `discover_available_links` — all available ELink linknames for a record |
| Bulk Workflows ([bulk-workflows.md](references/bulk-workflows.md)) | `cache_results_history` — upload PMIDs to the NCBI History Server for bulk retrieval |
| Utilities ([utilities.md](references/utilities.md)) | `verify_medical_spelling` — spell-check biomedical terms before searching; `match_raw_citations` — incomplete bibliographic citations → PMIDs |

**Bulk workflows (> ~10 PMIDs)**: never process IDs one-by-one. Upload via `cache_results_history` for a session handle (`webenv` + `query_key`), then pass it to `fetch_article_abstracts` or `find_linked_biological_data` for a single bulk call; slim with `jq` pipelines first. See the reference for full recipes (search→fetch, cross-db exploration, citation resolution, bulk retrieval with data slimming).
