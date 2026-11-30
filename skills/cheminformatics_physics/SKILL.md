---
name: cheminformatics-physics
description: >-
  Simulates 3D molecular physics, conformer ensembles, and CADD workflows: pH-dependent ligand and receptor protonation, ETKDGv3 3D conformer generation, dihedral/relaxed PES torsion scans, AutoDock Vina/smina docking, conformational ligand strain energy, PROTAC/macrocycle 3D geometry, and OpenMM molecular dynamics.
metadata:
  publisher: google
---

# RDKit Molecular Physics & 3D CADD Hub (`cheminformatics-physics`)

## Prerequisites

1. **`rdkit-general`**: read it before any workflow here.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` — that bypasses the PEP 723 `# /// script` dependency block.
3. **License notice**: if `.licenses/cheminformatics_physics_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user of the terms for the tools/data sources below, then (2) create the file recording the notification text and timestamp:
   - **AutoDock Vina**: Apache 2.0 (Trott & Olson 2010; Eberhardt et al. 2021)
   - **Open Babel**: GPLv2 (https://openbabel.org/; O'Boyle et al. 2011)
   - **OpenMM & PDBFixer**: MIT and LGPL (Eastman et al. 2017)
   - **OpenFF Sage**: Open Force Field Initiative (MIT)
   - **RCSB PDB** (https://www.rcsb.org/pages/policies) — used when `--receptor` is a 4-letter PDB ID

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **Decoupled protonation, user-specified alternatives**: protonate receptors and ligands **before** downstream docking/simulation. Default: `scripts/protonate_ligands.py` (Open Babel `OBPhModel::CorrectForPH`) for small molecules, `scripts/protonate_receptor.py` (OpenMM `Modeller` + `PDBFixer`) for proteins. If the user asks for an alternative method (e.g. Dimorphite-DL, Epik, Marvin `cxcalc`, OpenEye `fixpka`, PROPKA, PDB2PQR, `reduce`, custom rules), run it first to produce protonated `.sdf`/`.csv` or `.pdb`/`.pdbqt` files. Downstream scripts (`molecular_docking_vina.py`, `run_openmm_simulation.py`, etc.) accept an already-protonated system rather than calling protonation internally.
- **100% series coverage & batch verification**: never arbitrarily downsample a series for 3D conformer generation, Vina docking, or strain calculation. Wait for all batch jobs to finish and verify output CSV/SDF files contain all expected records before downstream ML comparisons or reports.

## Task Routing

Match the objective, **read the reference guide**, execute from `scripts/`:

### 1. Protonation, Conformers, PES Torsion Drives, Force Fields & Docking

- **Guides**: `references/3d_geometry_and_forcefields.md` (ETKDGv3 conformer ensembles, MMFF94s/UFF minimization, RMSD/TFD clusters, 3D shape descriptors: PMI, radius of gyration, 3D PSA); `references/relaxed_pes_strain_and_docking.md` (ligand/receptor protonation at target pH, wavefront relaxed PES torsion drives, bound strain ΔE_strain, Vina/smina docking).

| Script | Purpose |
|---|---|
| `protonate_ligands.py` | pH-dependent small-molecule protonation (`--ph 7.4` via Open Babel `OBPhModel::CorrectForPH`), pH-window microstate enumeration (`--enumerate-microstates`), 3D ETKDGv3 embedding (`--embed-3d`), `.sdf`/`.csv`/`.pdbqt` export. If user requests an alternative ligand protonation method, run that tool instead to produce protonated `.sdf`/`.csv`. |
| `protonate_receptor.py` | pH-dependent protein protonation (`--ph 7.4` via OpenMM `Modeller` + `PDBFixer`), solvent/altLoc cleanup, pocket centroid (`--ligand-resname`), `.pdb`/`.pdbqt` export. Alternative method if requested. |
| `molecular_docking_vina.py` | Consumes already-protonated receptor (`.pdb`/`.pdbqt`) and ligands (`.sdf`, `.mol`, `.csv`, `.smi`, or protonated SMILES); Vina/smina docking + matched-state bound strain (`--workers 4` for batch series) |
| `generate_3d_conformers.py` | ETKDGv3 conformer ensembles, MMFF94s/UFF minimization, RMSD pruning |
| `torsion_drive_scanner.py` | Relaxed PES torsion drive scans by wavefront propagation |
| `torsion_fingerprint_deviation.py` | TFD matrix, conformer clustering by internal dihedrals |
| `compute_3d_descriptors.py` | 3D conformer geometry/shape descriptors (PMI, radius of gyration, spherocity, asphericity, inertial shape factor, macrocycle conformer sampling) |

### 2. OpenMM Molecular Dynamics & Trajectory Analysis

- **Guide**: `references/openmm_molecular_dynamics.md` — ligand parameterization with OpenFF Sage (`openff-2.2.0`), `--charge-method auto` vs. `am1bcc`, OpenMM MD and trajectory analysis.
- `uv run scripts/run_openmm_simulation.py` — end-to-end small-molecule MD and physics relaxation via OpenMM + OpenFF Sage.
- `uv run scripts/openmm_trajectory_analyzer.py` — multi-frame trajectories (RMSD, RMSF, TFD, Butina clustering, representative centroid export).

## Protocol

1. **Inspect reference**: `view_file` the target guide above for CLI syntax, force-field flags, charge-method rules.
2. **Protonation, structure & charge preparation**: before docking/simulation, assign physiological protonation at target pH (`--ph 7.4`) via `protonate_ligands.py` (Open Babel) and `protonate_receptor.py` (OpenMM + PDBFixer), or the user-requested alternative, then pass protonated `.sdf`/`.csv` and `.pdb`/`.pdbqt` into the downstream script. Ensure explicit hydrogens (`Chem.AddHs`) and 3D ETKDGv3 coordinates before force-field minimization or OpenMM parameterization (`--charge-method auto` uses AmberTools `sqm` AM1-BCC when installed, falls back to RDKit MMFF94 with an explicit warning; pass `--charge-method am1bcc` to require AM1-BCC).
3. **Execute & verify**: run the designated script from `scripts/`; verify all output SDF/CSV/PDB files are populated on disk.
4. **Summarize in Markdown**: docking affinities (ΔG), strain energies (ΔE_strain), dihedral barriers, or MD trajectory metrics in the output directory, GFM tables + figures (`../rdkit_general/references/reporting_and_nomenclature_invariants.md`).
