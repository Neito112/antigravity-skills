---
name: cheminformatics-ml
description: >-
  Trains, benchmarks, and evaluates predictive SAR and QSAR/ADMET models for chemical series: small-N regularized regressors, nested cross-validation, Tukey HSD model tiering, scaffold/temporal splitting, matched molecular pairs (MMPA), similarity attribution maps, model persistence, and candidate scoring.
metadata:
  publisher: google
---

# RDKit Machine Learning & Predictive SAR Hub (`cheminformatics-ml`)

## Prerequisites

1. **`rdkit-general`**: read it before any workflow here.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` — that bypasses the PEP 723 `# /// script` dependency block.
3. **License notice**: if `.licenses/cheminformatics_ml_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user of the terms for the tools/data sources below, then (2) create the file recording the notification text and timestamp: **RDKit** BSD 3-Clause (Landrum et al.); **scikit-learn** BSD 3-Clause.

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **No downsampling**: train/evaluate on 100% of quantitatively labeled compounds in the curated series; never subsample to a small representative subset.
- **No ASCII structures or monospace tables**: never render structures, scaffolds, or tables as ASCII art or monospace blocks. Use `../rdkit_general/scripts/draw_molecules.py` or `../cheminformatics_reactions/scripts/render_mechanism.py`; GFM tables (see `../rdkit_general/references/reporting_and_nomenclature_invariants.md`).
- **Plot styling**: never use unstyled default matplotlib/seaborn palettes. Use `scripts/plot_archetypes.py` or `compat.py::set_safe_plot_style()`.
- **Interpretable attribution**: never plot anonymous circular fingerprint bit hashes (`FP_\d+`, `Bit_\d+`) as named feature-importance bars. Attribute importance with continuous physical/2D descriptors (`standardized_feature_coefficients` in `--output-metrics`).
- **Temporal split hygiene, zero time overlap**: never treat boolean flags (`False`/`True`) as chronological values (`False < True` is not a temporal split). Backfill true publication/patent dates (`document_year`, `publication_date`, `filing_date`, `priority_date`) when provenance is available, and make every temporal cut with an explicit `--time-cutoff <year_or_YYYY-MM-DD>` (`train <= cutoff`, `test > cutoff`) so max(t_train) < min(t_test), zero timestamp overlap.

## Task Routing

Match the objective, **read the reference guide**, execute from `scripts/`:

### 1. Small-N QSAR Benchmarking, TabFM, Splitting & Statistical Tiering

- **Guides**: `references/small_n_qsar_and_regularization.md` (regularized QSAR, nested CV, Tukey HSD tiering, standardized β coefficients); `references/tabfm_molecular_modeling.md` (zero-shot TabFM tabular foundation modeling); `references/hit_to_lead_and_sbdd.md` (scaffold/temporal splitting, Butina clustering, MaxMin diversity picking, positional analogue scanning).

| Script | Purpose |
|---|---|
| `congeneric_series_ml.py` | Central adaptive regularized QSAR benchmarking engine: 2D, fingerprint, hybrid, TabFM representations; nested CV; Tukey HSD tiering; standardized feature β coefficients (`--output-metrics`); serializes winning `.joblib` bundle |
| `scaffold_splitter.py` | Bemis-Murcko scaffold and cutoff-based temporal partitioning (`--split-method time --time-cutoff <year_or_YYYY-MM-DD>`), automatic true-date backfilling, zero time overlap |
| `cluster_compounds.py` | Butina clustering on Morgan fingerprint Tanimoto similarity |
| `diversity_picker.py` | MaxMin diversity selection |
| `positional_analogue_scanner.py` | Systematic positional analogue scanning of substituent positions |
| `ring_system_analyzer.py` | Ring systems and frequency distributions |
| `stereoisomer_enumerator.py` | Enumerates undefined stereocenters and double-bond isomers |

### 2. Physics vs. ML Benchmarking, Delta-Learning & Prospective Scoring

- **Guides**: `references/prospective_scoring_and_physics_benchmarking.md` (physics vs. ML `--eval-split test`, calibrated multi-variable Δ-ML, scoring prospective analogs across endpoints); `references/model_persistence_and_inference.md` (serializing/loading `.joblib` bundles, Tanimoto applicability domains).
- `uv run scripts/physics_ml_comparator.py` — physics (docking ΔG, strain ΔE_strain) vs. ML side-by-side (`--eval-split test`); fits calibrated multi-variable Δ-ML: ŷ = w₀ + w_ml·ŷ_ml + w_dock·(−ΔG_dock) + w_strain·ΔE_strain.
- `uv run scripts/predict_potency.py` — loads a `.joblib` model bundle, scores novel SMILES with applicability-domain validation.

### 3. MMPA, Activity Cliffs & Attribution Heatmaps

- **Guides**: `references/small_n_qsar_and_regularization.md` (Hussain-Rea MMPA, SALI activity cliffs, matched-pair delta distributions); `references/standard_agy_science_integration.md` (per-atom similarity attribution maps, sibling `rdkit-*` integration).
- `uv run scripts/mmpa_sar_analysis.py` — Hussain-Rea MMPA fragmentation (rank recurring transformations by raw standard score |μΔ|/σΔ), topological matched-pair shift analysis (`--min_similarity 0.60`, `--plot <out.png>`, `--paired_x_col <Delta_CNS_MPO|Delta_cLogP|Delta_TPSA|Delta_MW|Delta_RotB>` chosen to match the series optimization axis), SALI activity cliff detection.
- `uv run scripts/similarity_map_generator.py` — per-atom attribution and property heatmaps over a 2D depiction.

### 4. Scientific Reporting & Multi-Panel Visualization

- **Guide**: `references/scientific_reporting_and_visualization.md` — multi-panel plots (`plot_archetypes.py`), MPO radar charts, report assembly.
- Always use `--plot` flags (`mmpa_sar_analysis.py --plot`, `congeneric_series_ml.py --plot_parity --plot_coefficients`) and `uv run scripts/plot_archetypes.py` instead of freeform Matplotlib. If a custom plot is ever required, import styling helpers from `../rdkit_general/scripts/compat.py` (`from compat import PUBLICATION_PALETTE, apply_publication_spines, set_safe_plot_style; set_safe_plot_style()`) and call `apply_publication_spines(ax)` on every axis.
- `uv run scripts/mpo_pareto_radar.py` — normalized MPO radar charts and Pareto frontier overlays comparing candidate profiles.
- `uv run scripts/report_builder.py` — multi-section markdown deliverables with embedded figures.

## Protocol

1. **Inspect reference**: read the target guide in `references/` for CLI flags and modeling safeguards.
2. **Isolate partitions & train** (`congeneric_series_ml.py`): keep `train_cv` and `held_out_test` strictly separated (`--eval-split test`; never evaluate on pooled train+test sets); tier models by Tukey HSD.
3. **Benchmark physics vs. ML (100% series coverage)**: when physics/docking is requested, batch-dock 100% of the series via `../cheminformatics_physics/scripts/molecular_docking_vina.py --workers 4`, then run `physics_ml_comparator.py --eval-split test` (report docking and strain independently alongside calibrated multi-variable Δ-ML).
4. **Score candidates & summarize**: score novel designs via `predict_potency.py`; summarize metrics, GFM tables, and figures in the output directory.
