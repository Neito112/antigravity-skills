---
name: rdkit-general
description: >-
  Generates 2D chemical structure depictions (PNG/SVG), interactive HTML compound grids, standalone chemical applications/visualizers, and ChemDraw (.cdxml/.cdx) documents using ACS 1996 publication styling; validates IUPAC/stereochemical nomenclature and provides shared RDKit version compatibility helpers.
metadata:
  publisher: google
---

# RDKit General Foundation (`rdkit-general`)

2D depictions (`scripts/draw_molecules.py`), sortable interactive HTML structure grids (`scripts/interactive_grid_viewer.py`), ChemDraw `.cdxml`/`.cdx` conversion (`scripts/chemdraw_cdxml.py`), IUPAC/stereochemical nomenclature verification (`scripts/verify_chemical_nomenclature.py`), RDKit version compatibility + plotting helpers (`scripts/compat.py`), and patterns for standalone chemical applications/dashboards/visualizers on the `cheminformatics-*` skills (`references/rdkit_applications_and_visualizers.md`).

## Prerequisites

1. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` (bypasses the PEP 723 `# /// script` block).
2. **License notice**: if `.licenses/rdkit_general_LICENSE.txt` is missing from the workspace root, prominently notify the user of the terms below, then create the file recording the notification text and timestamp: **OPSIN** (Apache 2.0, https://opsin.ch.cam.ac.uk), **PubChem PUG REST** (https://pubchem.ncbi.nlm.nih.gov/docs/citation-guidelines) — used by `verify_chemical_nomenclature.py`; **RDKit** BSD 3-Clause (Landrum et al.).

## Core Rules

- **Run via `uv run <script.py>`** (no `python3` after `uv run`) so PEP 723 metadata resolves dependencies (`rdkit`, `polite-http`, `pandas`, etc.).
- **Write results to a file**: pass `--output` (or `--output_csv` / `--output_json` / `--output_sdf`); read back only what you need.
- **Never invent chemistry**: do not report a descriptor, price, CAS number, binding affinity, or vendor a script did not return. Cite the data source.
- **Do not modify skill scripts in place; never write scratch scripts for series harvesting/curation**: run existing scripts in `scripts/` (`--help`) directly. For harvesting ChEMBL/PubMed literature, merging patent tables, aligning/coalescing assay columns, splitting cohorts, computing descriptors, and plotting chemical space, read **`cheminformatics-core`** and use `curate_congeneric_corpus.py` / `descriptors.py`, not custom Python in `/tmp` or `scratch/`.
- **No ASCII structures, monospace tables, or Mermaid chemical/SAR diagrams**: never render structures, scaffolds, lead-optimization progressions (`Lead A -> Precursor B -> Drug C`), reaction schemes, or property tables as ASCII art, monospace blocks, or `mermaid` flowcharts (`flowchart LR`/`TD`). Render 2D depictions with `scripts/draw_molecules.py` (or `render_mechanism.py` for reactions); GFM tables. Read `references/reporting_and_nomenclature_invariants.md` for report formatting, GFM tables, `file://` links, IUPAC/stereochemical verification.
- **Publication styling (`scripts/compat.py`)**: prefer built-in `--plot` flags over freeform plotting. For custom Matplotlib/Seaborn code, import helpers from `scripts/compat.py`, call `set_safe_plot_style()` before creating figures (`layout="constrained"`), use `PUBLICATION_PALETTE`, call `apply_publication_spines(ax)` on every axis:

```python
from compat import PUBLICATION_PALETTE, apply_publication_spines, set_safe_plot_style
set_safe_plot_style()  # before plt.subplots(..., layout="constrained"); apply_publication_spines(ax) on every axis
```

Keep default opaque white backgrounds (`clearBackground = True`) or wrap 2D depictions in a white `.chem-svg-well` (`background: #ffffff; border-radius: 8px; padding: 8px;`) so ACS 1996 black (`#000000`) bonds stay legible in light/dark UIs; pair `--transparent` with `--dark-mode` on `draw_molecules.py` only when explicitly rendering light strokes on a dark canvas. Use `interactive_grid_viewer.py` for HTML compound grids (≥5 molecules).

## 1. Empirical Consistency & Full-Dataset Integrity

- **No downsampling/limits**: never downsample, slice, or impose artificial row limits on a chemical series. Featurize, evaluate, model 100% of the dataset.
- **Verify before writing**: complete batch computations and verify output CSV/SDF/JSON files exist and match reported metrics (r, ρ, R², RMSE, N) verbatim before drafting report text.
- **Primary-key joins & partition isolation**: preserve primary keys (`compound_id`, `inchikey`, `canonical_smiles`) when merging; keep `train_cv` and `held_out_test` strictly isolated.
- **Scoped missing-data handling**: never global `df.dropna()` across a dataset. Scope to the modeled target column (`df.dropna(subset=[target])`), route unlabeled compounds to prospective scoring, wrap per-molecule loops in `try/except`.
- **Programmatic nomenclature/topological verification** (`scripts/verify_chemical_nomenclature.py`): before citing systematic IUPAC names, macrocyclic ring sizes, or (R)/(S)/(E)/(Z) designations, verify via `uv run scripts/verify_chemical_nomenclature.py` (see `references/reporting_and_nomenclature_invariants.md`). If prochirality (`pro-R`/`pro-S`, `Re`/`Si`) or stereotopic/NMR equivalence (`homotopic` vs `enantiotopic` vs `diastereotopic`, which `Chem.CanonicalRankAtoms` does not distinguish even after `AssignStereochemistryFrom3D`) matters, use `uv run ../cheminformatics_reactions/scripts/prochirality.py --smiles "<SMILES>"` (`achiral_classes_by_element`).

## 2. Modern RDKit API Invariants & `compat.py` Scope

Read `references/rdkit_api_and_sanitization.md` for RDKit 2024.03+ fingerprint generators (`rdFingerprintGenerator`), `rdMolStandardize`, `SanitizeMol` valence recovery, `UpdatePropertyCache(strict=False)` before ring perception on unsanitized molecules, descending index deletion in `Chem.RWMol`.

- **`scripts/compat.py` scope**: RDKit runtime C++ version compatibility shim (`get_morgan_fingerprint`, `standardize_molecule`, `get_etkdg_params`, `safe_substruct_match`) + publication plot theming helper (`set_safe_plot_style`). **`compat.py` does NOT export domain descriptors or `calculate_cns_mpo`.**

## 3. Canonical Descriptor Schema

Read `references/descriptor_schema_and_canonicalization.md` for descriptor module locations (`Lipinski` vs `rdMolDescriptors` vs `Descriptors`), dataframe column normalization, custom descriptor code.

- **Short style (default, tables & plots)**: `MW`, `cLogP`, `TPSA`, `HBD`, `HBA`, `RotB`, `Fsp3`, `HeavyAtoms`, `Rings`, `AromaticRings`, `AliphaticRings`, `QED`, `SA_Score`
- **Snake style (Python dicts)**: `molecular_weight`, `clogp`, `tpsa`, `hbd`, `hba`, `rotatable_bonds`, `fraction_csp3`, `heavy_atom_count`, `ring_count`, `aromatic_ring_count`, `aliphatic_ring_count`, `qed`, `sa_score`

## 4. Imports & Visualization Executables

- **Module imports (`scripts/skill_paths.py`)**: when writing custom post-processing scripts, prepend the colon-separated directories printed by `scripts/skill_paths.py` to `PYTHONPATH` in the **same command** (each tool call runs in a fresh subshell; `skill_paths.py` is relative to the `rdkit_general` skill directory — pass the full path from another working directory) and import shared helpers (`from compat import set_safe_plot_style`), never hardcode absolute install paths:

```bash
PYTHONPATH="$(uv run scripts/skill_paths.py)${PYTHONPATH:+:$PYTHONPATH}" uv run scratch/apply_selection.py
```

- **2D depictions (`scripts/draw_molecules.py`)**: compound/grid depictions (`--input_csv`, `--ids`, `--legend_cols`; default opaque white backgrounds, or `--dark-mode` with `--transparent` for light strokes on dark surfaces).
- **Interactive HTML grid (`scripts/interactive_grid_viewer.py`)**: sortable HTML structure grids + property scatter plots for sets ≥5 molecules. **Critical UI rule**: (1) first `write_to_file` a placeholder `<artifact_dir>/interactive_compound_browser.html` with `ArtifactMetadata={"Summary": "...", "UserFacing": True, "RequestFeedback": False}` so the UI registers the artifact card, then run `uv run scripts/interactive_grid_viewer.py --output <artifact_dir>/interactive_compound_browser.html` to populate it. (2) Always link the viewer via its `<artifact_dir>/` path (`[interactive_compound_browser.html](file://<artifact_dir>/interactive_compound_browser.html)`), **never** a repository source workspace path (source `.html` links open raw HTML source, not the interactive preview).
- **ChemDraw `.cdxml`/`.cdx` (`scripts/chemdraw_cdxml.py`)**: SMILES/Molfiles → publication-styled `.cdxml` (`--style {acs1996,rsc,wiley}`), parse `.cdxml`/`.cdx` (`--format {smiles,sdf,json,rxn}`), audit `.cdxml` (`--inspect`). Read `references/chemdraw_cdxml_and_acs1996.md` when generating/parsing ChemDraw files.

## 5. Standalone Chemical Applications & Visualizers

When building a standalone chemical application, interactive molecule/SAR visualizer, or web dashboard, **always build on `rdkit-general` + companion `cheminformatics-*` skills**, never raw RDKit boilerplate:

- Read `references/rdkit_applications_and_visualizers.md` (visualization tools, turnkey HTML viewers, `PYTHONPATH` setup, responsive SVG, Antigravity host theme styling).
- **Turnkey zero-CDN HTML visualizers**: sandboxed artifact webviews block external JS CDNs (`3Dmol.js`, `SmilesDrawer`, `RDKit.js`, `Plotly`, `Chart.js`). Use `scripts/interactive_grid_viewer.py` for 2D compound browsers and SAR scatter dashboards.
- **Import verified skill modules via `skill_paths.py`**: in custom Python backends/multi-tab app generators, prepend the skill script directories printed by `scripts/skill_paths.py` to `PYTHONPATH` in the same command (`PYTHONPATH="$(uv run scripts/skill_paths.py)${PYTHONPATH:+:$PYTHONPATH}" uv run app.py`) and reuse `standardize_molecule`, `compute_standard_descriptors`, `calculate_cns_mpo`, `screen_structural_alerts` instead of re-coding descriptor/alert logic.
- **AGY theme, legibility & plot sizing**: include `<script src="/preload.js"></script>` in `<head>`; style custom HTML UIs with host-injected AGY CSS variables (`var(--background)`, `var(--card)`, `var(--border)`, `var(--foreground)`, `var(--muted-foreground)`, `var(--primary)`, `var(--accent)`), never overriding `:root`. Place ACS 1996 2D depictions in a high-contrast white `.chem-svg-well` (`background: #ffffff`) or enable `rdMolDraw2D.SetDarkMode(opts)` (`--dark-mode`); constrain embedded plots with `max-width: 100%; max-height: min(360px, 42vh); object-fit: contain;` so 300-DPI figures never overflow the viewport.
