---
name: cheminformatics-cofolding
description: >-
  Co-folds protein-ligand, protein-DNA/RNA, and covalent inhibitor complexes: prepares AlphaFold 3 JSON, Boltz-2 YAML, and Boltz API (boltz-2.1) inputs, extracts bound ligand poses from mmCIF/PDB, and computes 3D protein-ligand interaction fingerprints (PLIF) and pharmacophore overlaps.
metadata:
  publisher: google
---

# RDKit Biomolecular Co-Folding Hub (`cheminformatics-cofolding`)

## Prerequisites

1. **`rdkit-general`**: read it before any workflow here.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` — that bypasses the script's PEP 723 `# /// script` dependency block.
3. **Engine readiness & license prompt** — before co-folding inference, run `uv run scripts/check_cofolding_setup.py` and prompt the user (unless they already specified engine and terms):
   - **AlphaFold 3 weights (`af3.bin.zst`) found** (via `--model-dir`, `AF3_MODEL_DIR`, or `~/.cache/alphafold3`): ask to confirm **AlphaFold 3** under the Google DeepMind AlphaFold 3 Model Parameters Terms of Use (Non-Commercial Use Only) (`--accept-af3-terms`), **Boltz-2** (`--engine boltz2`, MIT, commercial-safe), or hosted **Boltz API** (`--engine boltz-api`, `boltz-2.1`).
   - **Weights not found**: ask whether to (a) supply a local `--model-dir` (or set `AF3_MODEL_DIR`) containing `af3.bin.zst`, (b) run **Boltz-2** (MIT open-source weights), or (c) run hosted **Boltz API** (`boltz-2.1`). Never silently substitute Boltz-2 when `--engine af3` was requested.
   - **Boltz API credentials (`--engine boltz-api`, optional)**: check `grep -sq "^BOLTZ_API_KEY=" ~/.env` via the `credentials` skill (optional `BOLTZ_BASE_URL` defaults to `https://api.boltz.bio`). Live keys (`sk_bc_*_live_*`) run GPU inference and return real structures plus `binding_confidence` and `optimization_score`; test keys (`sk_bc_*_test_*`) return zero-cost synthetic placeholders for pipeline testing. Never print or inspect `~/.env`; `check_cofolding_setup.py` and `run_cofolding_inference.py` load it automatically via `python-dotenv`.
   - **OpenProtein credentials (`--engine esmfold2`, optional)**: check `grep -sq "^OPENPROTEIN_USERNAME=" ~/.env && grep -sq "^OPENPROTEIN_API_KEY=" ~/.env` via the `credentials` skill. Never print or inspect `~/.env`; the scripts load it automatically via `python-dotenv`.
   - Record the accepted license notice and timestamp in `.licenses/cheminformatics_cofolding_LICENSE.txt`.

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **CPU / Apple Silicon**: do not skip co-folding on CPU-only or Apple Silicon hosts; pass `--skip-data-pipeline` (`--msa-free` / `msa: empty`) when running without an NVIDIA GPU so `run_cofolding_inference.py` applies CPU/MPS flags, or use `--engine boltz-api` to offload inference to the Boltz cloud API.
- **100% dataset processing**: process all quantitatively labeled compounds and score all prospective patent structures in a series; no arbitrary subsampling.
- **Engine & license disclosure**: inspect `inference_metadata.json` / `confidence_summary.json` and explicitly report which engine (**AlphaFold 3**, **Boltz-2**, **Boltz API (`boltz-2.1`)**, or **ESMFold2**) and license generated the 3D complex.
- **Explicit ligand chain**: when extracting poses/contacts with `scripts/extract_cofolded_complex.py`, always pass `--ligand-chain` and `--ligand-smiles` explicitly whenever known, so a protein chain is never misidentified as a small-molecule ligand.

## Task Routing

Match the objective, **read the reference guide**, execute from `scripts/`:

### 1. Environment Check, Input Preparation & Multi-Engine Inference

- **Guide**: `references/af3_input_schema_and_ligands.md` — AF3 JSON, Boltz-2 YAML, Boltz API (`boltz-2.1`) JSON inputs, covalent `bondedAtomPairs`, pocket constraints (`--pocket-residues`), DNA/RNA duplex chains, RDKit 3D pre-flight checks, multi-engine weights/caches for `af3`, `boltz2`, `boltz-api`, `esmfold2`.
- `uv run scripts/check_cofolding_setup.py` — diagnoses container runtime, GPU/MPS availability, engines/weights/API credentials.
- `uv run scripts/prepare_cofolding_input.py` — writes AF3 JSON (`--output-json`), Boltz-2 YAML (`--output-boltz-yaml`), Boltz API JSON (`--output-boltz-api-json`) for protein, SMILES/CCD ligand, DNA/RNA, covalent complexes, with RDKit 3D conformer pre-flight check.
- `uv run scripts/run_cofolding_inference.py` — inference (`--engine {af3,boltz2,boltz-api,esmfold2,auto}`, `--json-path`, `--output-dir`, `--boltz-model`, `--num-samples`).

### 2. Pose Extraction, PLIF Contacts & Pharmacophore Overlap

- **Guide**: `references/af3_cadd_and_pose_analysis.md` — extracting predicted ligand poses from mmCIF/PDB, computing 3D protein-ligand interaction fingerprints (PLIF), 3D pharmacophore feature map overlap.
- `uv run scripts/extract_cofolded_complex.py` — extracts predicted ligand from output mmCIF/PDB with exact bond orders and confidence/binding metrics (`--ligand-chain`, `--ligand-smiles`, `--output-sdf`, `--output-csv`).
- `uv run scripts/compute_plif.py` — PLIF (H-bonds, π-stacking, salt bridges, hydrophobic contacts) from an mmCIF/PDB complex.
- `uv run scripts/feature_map_3d_scorer.py` — 3D RDKit pharmacophore feature map overlap between aligned poses.

## Protocol

1. **Check setup & confirm engine**: run `check_cofolding_setup.py`; confirm `af3` vs `boltz2` vs `boltz-api` vs `esmfold2` (see `references/af3_input_schema_and_ligands.md`).
2. **Prepare inputs & run inference**: `prepare_cofolding_input.py` (`--output-json`, `--output-boltz-yaml`, `--output-boltz-api-json`, `--msa-free`), then `run_cofolding_inference.py`.
3. **Extract pose & profile interactions**: `extract_cofolded_complex.py` (explicit `--ligand-chain`, `--ligand-smiles`) and `compute_plif.py`.
4. **Summarize in Markdown** (output directory): active engine, `iptm`, `plddt`, Boltz `binding_confidence` / `optimization_score` (boltz-api only), binding contacts, GFM tables.
