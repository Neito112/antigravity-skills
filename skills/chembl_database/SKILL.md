---
name: chembl-database
description: >
  Query ChEMBL for bioactive molecules, drug targets, bioactivity data, approved drugs, and chemical structures. Use when the user asks about compounds, targets, IC50/Ki values, drug mechanisms, or structure searches.
metadata:
  publisher: google
---

# ChEMBL Database Query

## Prerequisites

1. **`uv`**: read the `uv` skill; ensure `uv` is installed and on PATH.
2. **License notice**: if `.licenses/chembl_database_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user to check terms at https://chembl.gitbook.io/chembl-interface-documentation/about, then (2) create the file recording the notification text and timestamp.

## Core Rules

- **Use the utility script only**: ALWAYS use `scripts/chembl_api.py` for all ChEMBL API interactions, including status checks. NEVER use `curl` or custom Python requests — the script enforces rate limits and retries on network errors.
- **`--output` is required** for every subcommand. Results are JSON written to that file; read it with `jq` or code. List results are wrapped in a JSON array keyed by endpoint name (e.g. `molecules`, `activities`).
- If this skill is used, mention it in the output.

## Usage

```bash
uv run scripts/chembl_api.py <subcommand> --output <file> [options]
```

### Status

```bash
uv run scripts/chembl_api.py status --output /tmp/status.json
```

### Molecules

```bash
uv run scripts/chembl_api.py molecule --id CHEMBL25 --output /tmp/mol.json
uv run scripts/chembl_api.py molecule --search "aspirin" --limit 3 --output /tmp/mol_search.json
uv run scripts/chembl_api.py molecule --ids "CHEMBL25;CHEMBL1642" --limit 10 --output /tmp/mol_batch.json
uv run scripts/chembl_api.py molecule --filter molecule_properties__mw_freebase__lte=500 --limit 5 --output /tmp/mol_filter.json
uv run scripts/chembl_api.py molecule --filter molecule_properties__mw_freebase__range=150,200 --limit 5 --output /tmp/mol_range.json
uv run scripts/chembl_api.py molecule --id CHEMBL25 --dl_format sdf --output /tmp/aspirin.sdf
```

SDF/MOL files can go directly to PyMOL or RDKit for 3D visualization/analysis.

### Targets

```bash
uv run scripts/chembl_api.py target --search "EGFR" --limit 5 --output /tmp/targets.json
uv run scripts/chembl_api.py target --id CHEMBL203 --output /tmp/egfr.json
```

### Bioactivity

```bash
uv run scripts/chembl_api.py activity --id 31863 --output /tmp/act.json
uv run scripts/chembl_api.py activity --search "EGFR" --limit 5 --output /tmp/act_search.json
uv run scripts/chembl_api.py activity --filter target_chembl_id=CHEMBL203 standard_type=IC50 --limit 10 --output /tmp/egfr_ic50.json
uv run scripts/chembl_api.py activity --filter target_chembl_id=CHEMBL203 standard_type=IC50 --limit 5 --normalize --output /tmp/egfr_normalized.json
```

Bioactivity values use mixed units (nM, µM, pM). Use `--normalize` to convert all to nM; each record then includes `normalized_value_nM` and `normalization_note`.

### Drugs

```bash
uv run scripts/chembl_api.py drug --id CHEMBL25 --output /tmp/drug.json
uv run scripts/chembl_api.py drug_indication --filter molecule_chembl_id=CHEMBL25 --limit 10 --output /tmp/indications.json
uv run scripts/chembl_api.py drug_indication --filter molecule_chembl_id=CHEMBL25 max_phase_for_ind=4.0 --limit 10 --output /tmp/approved_indications.json
uv run scripts/chembl_api.py drug_warning --limit 5 --output /tmp/warnings.json
uv run scripts/chembl_api.py mechanism --filter molecule_chembl_id=CHEMBL25 --limit 5 --output /tmp/mech.json
```

### Structure Searches (server-side, no local RDKit needed)

```bash
uv run scripts/chembl_api.py similarity --smiles "CC(=O)Oc1ccccc1C(=O)O" --similarity 85 --limit 5 --output /tmp/similar.json
uv run scripts/chembl_api.py substructure --smiles "c1ccccc1" --limit 5 --output /tmp/substruct.json
```

### Compound Image (SVG default, max 500 px)

```bash
uv run scripts/chembl_api.py image --id CHEMBL25 --output /tmp/chembl25.svg
```

Options: `--dimensions` (px, max 500, default 500), `--engine` (default `rdkit`), `--img_format` `svg` (default) or `png`.

### Cross-Referencing (UniProt, Ensembl, PubChem, …)

```bash
uv run scripts/chembl_api.py target --filter target_components__accession=P00533 --limit 5 --output /tmp/uniprot_target.json
uv run scripts/chembl_api.py chembl_id_lookup --id CHEMBL203 --output /tmp/lookup.json
uv run scripts/chembl_api.py xref_source --limit 10 --output /tmp/xrefs.json
```

Tip: `target_component` gives UniProt accessions, gene names, and protein sequences for a target.

### Pagination

All list endpoints support `--limit` / `--offset`. Response includes `page_meta` (`total_count`, `limit`, `offset`, `next`, `previous`); page with successive `--offset` values.

```bash
uv run scripts/chembl_api.py molecule --limit 2 --offset 0 --output /tmp/page1.json
uv run scripts/chembl_api.py molecule --limit 2 --offset 2 --output /tmp/page2.json
```

## Other Endpoints

```bash
uv run scripts/chembl_api.py <subcommand> --output <file> [--id ID | --ids ID1;ID2 | --search QUERY] [--limit N] [--offset N] [--filter KEY=VAL ...]
```

| Subcommand | Searchable | What it is |
|---|---|---|
| `molecule` | yes | Molecules/compounds — primary entry point |
| `target` | yes | Drug targets (proteins, organisms, …) |
| `activity` | yes | Bioactivity data (IC50, Ki, EC50, …) |
| `drug` | no | Approved drugs |
| `mechanism` | no | Mechanisms of action |
| `assay` | yes | Assay descriptions |
| `similarity` / `substructure` | no | Structure search (special) |
| `image` | no | Compound image download (special) |
| `status` | no | API status check (special) |
| `activity_supp`, `assay_class`, `atc_class`, `binding_site`, `biotherapeutic`, `cell_line`, `chembl_id_lookup`, `chembl_release`, `compound_record`, `compound_structural_alert`, `document`, `document_similarity`, `drug_indication`, `drug_warning`, `go_slim`, `metabolism`, `molecule_form`, `organism`, `protein_classification`, `source`, `target_component`, `target_relation`, `tissue`, `xref_source` | `chembl_id_lookup`, `document`, `protein_classification` searchable; rest no | See `references/api_endpoints.md` for full endpoint + filter-operator list |

## Common Options

| Flag | Meaning |
|---|---|
| `--output FILE` | **Required.** Output file path. |
| `--id ID` | Fetch one record by ID. |
| `--ids ID1;ID2;…` | Batch fetch. |
| `--search QUERY` | Free-text search (searchable endpoints only). |
| `--limit N` | Max results (default 5). |
| `--offset N` | Pagination offset. |
| `--filter KEY=VAL` | Filter(s); repeatable. |
| `--normalize` | Activity only: normalize values to nM. |
| `--dl_format sdf\|mol` | Molecule only: download structure file. |

## Workflow

1. `status --output /tmp/status.json` to verify the API.
2. Search targets, molecules, or drugs with the relevant subcommand.
3. Read the output JSON; use returned IDs to fetch detail records.
4. Query `activity` with filters for bioactivity; use `--normalize` when comparing values across studies.
5. Use `similarity` / `substructure` for server-side structure queries.
6. Download images with `image`, structure files with `molecule --dl_format sdf`.
7. Cross-reference UniProt via `target --filter target_components__accession=<UniProt>`.
