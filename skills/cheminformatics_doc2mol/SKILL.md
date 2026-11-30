---
name: cheminformatics-doc2mol
description: >-
  Extracts and curates validated chemical structures from patents, literature, synthesis procedures, and Markush core/R-group tables: resolves IUPAC names via OPSIN and PubChem, retrieves Google Patents full text and assay tables, and exports curated SDF/CSV.
metadata:
  publisher: google
---

# RDKit Chemical Document Intelligence Hub (`cheminformatics-doc2mol`)

## Prerequisites

1. **`rdkit-general`**: read it before any workflow here.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` — that bypasses the PEP 723 `# /// script` dependency block (`polite-http`, `rdkit`, etc.).
3. **License notice**: if `.licenses/cheminformatics_doc2mol_LICENSE.txt` is missing from the workspace root, prominently notify the user of the terms below, then create the file recording the notification text and timestamp: **RDKit** BSD 3-Clause (https://www.rdkit.org/); **OPSIN** (Apache 2.0, https://opsin.ch.cam.ac.uk), **NCI CACTUS** (https://cactus.nci.nih.gov/chemical/structure) — `iupac_resolver.py`, `patent_fetcher.py`; **PubChem PUG REST**, **NCBI E-utilities** (https://www.ncbi.nlm.nih.gov/home/about/policies/) — `iupac_resolver.py`, `patent_fetcher.py`, `paper_fetcher.py`, `precedent_lookup.py`; **Google Patents** (https://patents.google.com), **ChEMBL / EMBL-EBI** (CC BY-SA 3.0, https://chembl.gitbook.io/chembl-interface-documentation) — `patent_fetcher.py`, `paper_fetcher.py`, `precedent_lookup.py`; **ORD** (CC BY-SA 4.0, https://open-reaction-database.org) — `precedent_lookup.py`.

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **Exhaustive production patent retrieval**: in production curation, leave `--limit` unset (`None`, default) on `scripts/patent_fetcher.py` (`--limit` is only for quick connectivity/smoke tests). Patent databases index synthetic intermediates before exemplified active leads; letting multi-page pagination and OPSIN resolution run to completion ensures no active examples are missed.
- **Predecessor + lead composition-of-matter patent families**: when curating a medicinal chemistry series to study structural transitions (scaffold hops, ring closures, bioisosteres), ingest the primary composition-of-matter patent families (`--include-family`, 150 ≤ MW ≤ 900 Da) for **both** the structural predecessor and the optimized lead series, alongside target-wide ChEMBL bioactivity records (`target_chembl_id`). See `references/synthesis_and_patent_retrieval.md` for patent family, HTML table, and grouped chiral peak rules.
- **Google Patents full-text HTML tables & grouped chiral separations**: always run `scripts/patent_fetcher.py` (never write custom `requests`/`BeautifulSoup` Google Patents scrapers). It parses full-text HTML `<table>` potency rows (`Example N`), propagates shared parent synthesis headings across grouped chiral SFC peaks (`Peak 1`/`Peak 2`), repairs OCR locant typos (`repair_chemical_ocr_text()`), and resolves IUPAC names via OPSIN.
- **Comprehensive bioactivity & ADMET extraction**: capture all secondary bioassays, mutant panels, cellular assays, and ADMET/PK endpoints (CL_int, P_app, efflux ratios, log D, off-target selectivity) in addition to primary Ki / IC50.
- **Scaffold triage & two-tier patent role retention**: patent harvests are associative (reagents, prior art), so always triage `patent_fetcher.py` outputs with `../cheminformatics_core/scripts/library_search.py` (`--scaffold_survey`, then `--query_scaffold` with `--max_mw 900 --max_logp 8.0 --max_tpsa 250 --max_rotb 20`) before `curate_congeneric_corpus.py`. Retain both quantitatively labeled compounds (`dataset_role='labeled_train_eval'`) and unlabeled exemplified patent leads (`dataset_role='prospective_patent'`).

## Task Routing

Match the objective, **read the reference guide**, execute from `scripts/`:

### 1. Nomenclature & Text/OCR Sanitization

- **Guide**: `references/nomenclature_and_text.md` — sanitizing OCR/PDF chemical text, repairing broken SMILES, resolving systematic IUPAC names via OPSIN/PubChem/CACTUS.
- `uv run scripts/chemical_text_sanitizer.py` — repairs typography, OCR, line-break/zero-to-oxygen SMILES corruptions.
- `uv run scripts/iupac_resolver.py` — resolves IUPAC names, trade names, development codes, CAS numbers via OPSIN, PubChem, CACTUS in cascade.

### 2. Patent Tables & Markush Enumeration

- **Guide**: `references/markush_and_patent_tables.md` — assembling Markush core scaffolds (`[*:1]`, `[*:2]`) with R-group substituent tables.
- `uv run scripts/markush_assembler.py` — combines a generic core with an R-group substituent table into enumerated, validated structures.

### 3. Synthesis Procedures, Paper Harvesting & Public Patent Retrieval

- **Guide**: `references/synthesis_and_patent_retrieval.md` — harvesting patents (`patent_fetcher.py`), academic papers (`paper_fetcher.py`), ORD/USPTO or patent reaction precedents, extracting experimental procedures.
- `uv run scripts/patent_fetcher.py` — patent structures from ChEMBL/PubChem; expands patent families (`--include-family`); parses Google Patents full-text HTML biological assay tables (`Example N`) via OPSIN into one unified CSV.
- `uv run scripts/paper_fetcher.py` — academic literature structures, `paper_compound_id` labels (`1a`, `2b`), pivoted WT/mutant/ADMET bioassay columns from ChEMBL and PubMed/PubChem (`--pmids`, `--chembl-docs`, `--dois`, `--output-csv`).
- `uv run scripts/precedent_lookup.py` — ORD/USPTO reaction corpora via pre-indexed ORD v2 API + vectorized DRFP similarity and patent literature (`--api all`) via batched PubChem + Google Patents XHR/HTML, clustering condition/yield distributions across single reactions or multi-step routes (`--batch-json`).
- `uv run scripts/procedure_extractor.py` — parses experimental synthesis paragraphs into products, salts, yields, LC-MS parent ions.

### 4. SAR Table Extraction & Series Curation

- **Guide**: `references/sar_tables_and_curation.md` — normalizing bioassay SAR tables (`<`, `>`, `=`), converting molar potency to pActivity, auditing series completeness.
- `uv run scripts/sar_table_extractor.py` — parses assay tables, normalizes inequality operators (`<`, `>`, `=`), converts molarity to pActivity.
- `uv run scripts/document_mol_curator.py` — canonicalizes structures, deduplicates via InChIKey, exports CSV/SDF/HTML.

## Protocol

1. **Inspect reference**: `view_file` the target guide in `references/` for detailed flags and edge cases.
2. **Execute modular script (do not rush or cap)**: run the `scripts/` utility with `--output-csv` / `--output-sdf` and no `--limit` caps; let multi-page API/OPSIN resolution complete.
3. **Triage & curate**: triage patent harvests with `library_search.py` (`--scaffold_survey` → `--query_scaffold`), then run `document_mol_curator.py` or `curate_congeneric_corpus.py`.
4. **Summarize**: extraction yields, provenance breakdowns, GFM tables in a markdown summary in the output directory; 2D depictions (`../rdkit_general/scripts/draw_molecules.py`); for compound sets (≥5 molecules) an interactive HTML viewer via `../rdkit_general/scripts/interactive_grid_viewer.py` (or pass `--output-html` and `--output-structures-png` to `../cheminformatics_core/scripts/curate_congeneric_corpus.py`).
