---
name: cheminformatics-core
description: >-
  Computes RDKit physicochemical descriptors (MW, cLogP, TPSA, CNS MPO, SA score), PAINS/Brenk structural alerts, pH 7.4 ionization, congeneric series curation, activity cliffs, combinatorial library enumeration, vendor pricing, and organometallic %V_bur sterics.
metadata:
  publisher: google
---

# RDKit Cheminformatics Hub (`cheminformatics-core`)

## Prerequisites

1. **`rdkit-general`**: read it before any workflow here.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` — that bypasses the PEP 723 `# /// script` dependency block.
3. **License notice**: if `.licenses/cheminformatics_core_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user of the terms for the tools/data sources below, then (2) create the file recording the notification text and timestamp:
   - **RDKit**: BSD 3-Clause (https://www.rdkit.org/)
   - **PubChem PUG REST** (https://pubchem.ncbi.nlm.nih.gov/docs/citation-guidelines) — used by `bioassay_data_curator.py`, `find_coupling_partners.py`, `enumerate_matrix_library.py`, `chemical_vendor_resolver.py`, `validate_chemical_table.py`
   - **ChEMBL / EMBL-EBI** (CC BY-SA 3.0, https://chembl.gitbook.io/chembl-interface-documentation) — used by `curate_congeneric_corpus.py`, `bioassay_data_curator.py`
   - **NIST Chemistry WebBook** (https://webbook.nist.gov/chemistry/) — used by `nist_webbook_fetcher.py`
   - **Enamine** (https://enamine.net), **MolPort** (https://www.molport.com), **Chemspace** (https://chem-space.com) vendor catalogues — used by `screen_compound_pricer.py`, `chemical_vendor_resolver.py`
4. **Optional live vendor pricing credentials**: if querying live MolPort/Chemspace pricing via `screen_compound_pricer.py` (not offline catalog CSVs), read the `credentials` skill and check `~/.env` without printing secret values (`grep -sq '^MOLPORT_API_KEY=.\+' ~/.env`, `grep -sq '^CHEMSPACE_API_KEY=.\+' ~/.env`).

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **No ASCII structures or monospace tables**: GFM tables only; render 2D depictions with `../rdkit_general/scripts/draw_molecules.py` (see `../rdkit_general/references/reporting_and_nomenclature_invariants.md`).
- **Large datasets**: for out-of-core SDF streaming, two-tier substructure prescreening, or bulk similarity, follow `references/performance_and_optimizations.md`.

## Task Routing

Match the objective, **read the reference guide**, execute from `scripts/`:

### 1. Standardization, Descriptors & Corpus Curation

- **Guides**: `references/corpus_curation_and_scaffold_triage.md` (curating series with `curate_congeneric_corpus.py`; patent triage with `--scaffold_survey` / `--query_scaffold`; `--panels` / `--plot-only`; PubChem µM vs nM units); `references/api_reference.md` (2D RDKit descriptors, Pfizer CNS MPO `calculate_cns_mpo`, standardization, pH 7.4 ionization).
- **Series pipeline**: when curating a patent/catalog harvest, **triage first** with `uv run scripts/library_search.py --scaffold_survey`, then filter to target series cores with `--query_scaffold '<scaffold>'` (raise `--max_mw 900 --max_logp 8.0 --max_tpsa 250 --max_rotb 20` so macrocycles/larger analogues are retained; never paste a Murcko SMILES into `--query_smarts`). Then run `uv run scripts/curate_congeneric_corpus.py` (`--input-csv`, `--chembl-docs` / `--pmids`, `--col-map` / `--rename-cols`, `--group-by`, `--split-by`, `--panels`, `--highlight`, `--plot-only`) to merge literature + triaged patent tables, coalesce heterogeneous endpoint columns via `--col-map` (e.g. `--col-map "Unified_Ki_nM=colA|colB"`), deduplicate by `canonical_smiles` merging provenance (`all_sources`, `patent_example_id`), compute 13 canonical descriptors + CNS MPO + SA_Score, and emit master + per-cohort (`--split-by`) CSVs/SDFs, a GFM summary table, and a multi-panel chemical space plot.

| Script | Purpose |
|---|---|
| `descriptors.py` | Canonical 13-property featurizer, column normalizer (`DescriptorCanonicalizer`), Pfizer CNS MPO scorer (`calculate_cns_mpo` lives here, never in `compat.py`) |
| `filter_catalogs.py` | PAINS/Brenk/NIH/ZINC structural alerts, CNS MPO screening |
| `standardize_molecule.py` | Salt stripping, charge neutralization, tautomer canonicalization |
| `standardize_physiological_ionization.py` | Predominant pH 7.4 protonation microstates across a CSV |
| `peptide_helm_converter.py` | Peptide sequences, FASTA, HELM → molecules |
| `synthetic_accessibility_scorer.py` | Ertl & Schuffenhauer SA_Score (1 easy–10 hard) |
| `compute_descriptors.py` | Single-SMILES 2D properties, complexity indices, alert flags |
| `bioassay_data_curator.py` | Fetches/normalizes/caches ChEMBL/PubChem bioassay SAR datasets and activity cliffs (`--pmids`, `--chembl-docs`, `--pubchem_aid`, `--input_csv`) |
| `nist_webbook_fetcher.py` | NIST WebBook thermochemistry (ΔfH°, T_boil, T_fus, Antoine constants, 2D MOL) |
| `pareto_frontier_optimizer.py` | Non-dominated multi-objective lead selection |
| `../rdkit_general/scripts/draw_molecules.py` | 2D depictions PNG/SVG (`--input_csv`, `--ids`, `--legend_cols`) |

### 2. DataFrames, Pricing, Ecosystem Integration & Performance

- **Guides**: `references/chemical_pricing_and_procurement.md` (vendor pricing, pack tiers, $/mg); `references/chemical_supplier_apis.md` (CAS resolution, supplier lookup `resolve-cas`, `lookup-suppliers`); `references/pandas_and_dataframe_integration.md` (validating chemical DataFrames, SDF I/O, interactive HTML grids); `references/ecosystem_integrations.md` (Open Babel format conversion, external toolkits); `references/performance_and_optimizations.md` (parallel descriptors, large libraries).

| Script | Purpose |
|---|---|
| `screen_compound_pricer.py` | Supplier pricing/pack tiers (MolPort, Chemspace, Mcule, Enamine, Sigma-Aldrich), normalized to $/mg |
| `chemical_vendor_resolver.py` | CAS resolution, supplier lookup (`resolve-cas`, `lookup-suppliers`) |
| `../rdkit_general/scripts/interactive_grid_viewer.py` | Interactive HTML compound grid, sortable properties |
| `validate_chemical_table.py` | Parallel integrity audit of SMILES, CAS, property, vendor columns |
| `format_converter_openbabel.py` | Format conversion via Open Babel, native RDKit fallback |

### 3. Reactions, SMARTS, Library Space & Coupling Partners

- **Guides**: `references/chemical_reactions_and_smarts.md` (Reaction SMARTS, substructure/MCS, one-step retrosynthesis); `references/library_and_reaction_space_search.md` (coupling partners, M×N matrix enumeration, virtual screening).

| Script | Purpose |
|---|---|
| `chemical_reaction.py` | Builds, validates, applies Reaction SMARTS |
| `substructure_search.py` | SMARTS matching, MCS alignment with 2D highlighting |
| `find_coupling_partners.py` | Streams commercial coupling partners from PubChem, runs in-silico reaction, profiles products |
| `library_search.py` | Scaffold survey (`--scaffold_survey`), scaffold filtering (`--query_scaffold`), virtual screening |
| `enumerate_matrix_library.py` | M×N combinatorial enumeration with property profiling |
| `retrosynthesis_decomposer.py` | One-step disconnections, RECAP tree, BRICS synthon sourcing |

### 4. Organometallics, Ligand Sterics, Coordination Stereochemistry & Catalytic Cycles

- **Guides**: `references/coordination_chemistry_and_dative_bonds.md` (dative bonds `->`, CBC MLX valence electrons, `horizon_perspective` rendering); `references/ligand_descriptors_and_buried_volume.md` (SambVca %V_bur, Tolman cone angles, 2D steric maps).

| Script | Purpose |
|---|---|
| `organometallic_standardizer.py` | Dative bond normalization, oxidation state, 18e counting (`--render --render_style horizon_perspective`) |
| `ligand_steric_descriptors.py` | Buried volume %V_bur, Tolman cone angle |
| `catalytic_reaction_engine.py` | Curated Reaction SMARTS for cross-couplings, C-H activation, metathesis |
| `coordination_complex_builder.py` | Assembles/minimizes 3D transition-metal coordination polyhedra |
| `render_steric_map.py` | 2D topographic steric contour maps around metal coordination sphere |

### 5. Patent Literature Retrieval & Document Series Curation (`cheminformatics-doc2mol`)

When extracting chemical series or assay tables from patents/papers, read `../cheminformatics_doc2mol/SKILL.md` via `view_file` and run `uv run ../cheminformatics_doc2mol/scripts/patent_fetcher.py` and `uv run ../cheminformatics_doc2mol/scripts/document_mol_curator.py` (never write custom `requests`/`BeautifulSoup` Google Patents scrapers).

## Protocol

1. **Scope & quantity**: when pricing with `screen_compound_pricer.py`, if the user has not specified a purchase quantity, ask how much material per compound (e.g. 1–2 mg vs 20–50 mg) before passing `--target-amount-mg <amount>`.
2. **Inspect reference**: `view_file` the target guide above for exact CLI flags and edge cases.
3. **Execute or adapt via scratch**: run `uv run scripts/...`; if custom logic is needed, copy the template script to `scratch/` first (`cp scripts/... scratch/...`).
4. **Summarize**: GFM tables + 2D depictions (`../rdkit_general/scripts/draw_molecules.py`). For compound sets (≥5 molecules), register placeholder `<artifact_dir>/interactive_compound_browser.html` via `write_to_file` (`UserFacing: True`), populate with `../rdkit_general/scripts/interactive_grid_viewer.py --output <artifact_dir>/interactive_compound_browser.html`, and always link `[interactive_compound_browser.html](file://<artifact_dir>/interactive_compound_browser.html)` from the `<artifact_dir>/` artifact directory (never link a source-code workspace path for `.html` files).
