---
name: cheminformatics-reactions
description: >-
  Proposes and models organic reactions, retrosynthesis, multi-step synthesis routes, intramolecular cyclizations, and reaction SMARTS: checks experimental precedents first, validates atom conservation, prochirality (pro-R/pro-S, Re/Si), topicity, 1H/13C NMR equivalence, and stereogenesis, and renders 2D curved-arrow mechanisms.
metadata:
  publisher: google
---

# RDKit Chemical Reactions & Mechanism Arrows (`cheminformatics-reactions`)

## Prerequisites

1. **`rdkit-general`**: read it first.
2. **`uv`**: read the `uv` skill; ensure `uv` is on PATH. Run scripts as `uv run /path/to/script.py ...` (or `python3 /path/to/script.py ...`); **never** `uv run python3 /path/to/script.py` (bypasses the PEP 723 `# /// script` block).
3. **License notice**: if `.licenses/cheminformatics_reactions_LICENSE.txt` is missing from the workspace root, prominently notify the user of the terms below, then create the file recording the notification text and timestamp: **RDKit** BSD 3-Clause (Landrum et al.); **ORD** (CC BY-SA 4.0, https://open-reaction-database.org), **PubChem PUG REST**, **Google Patents** (https://patents.google.com) — when running `../cheminformatics_doc2mol/scripts/precedent_lookup.py`.

## Core Rules

- Follow all core rules in `../rdkit_general/SKILL.md`.
- **Precedent-first**: before proposing a reaction, conditions, or route (unless the user says otherwise), search ORD/USPTO + Google Patents via `uv run ../cheminformatics_doc2mol/scripts/precedent_lookup.py --api all` (`--product "<TARGET_SMILES>"`, `--reaction-smiles "R_SMILES>>P_SMILES"`, or `--batch-json <steps.json>`) plus peer-reviewed literature (`pubmed-database`, `literature-search-openalex`). Adopt/adapt attested routes/conditions (cite ORD IDs, patent numbers, DOIs/PMIDs); design de novo steps only when no viable precedent exists and label them as proposed extensions.
- **Electron-pushing arrows on every transformation**: every proposed/depicted reaction, cyclization, or synthesis step must be a 2D diagram with curved electron-pushing arrows (Crimson `#E11D48`) from `scripts/render_mechanism.py`. Never a straight arrow or static precursor/product grid.
- **Decompose cofactor/catalyst-mediated reactions**: never depict a composite net reaction as one concerted step without the cofactor/catalyst. Always include its explicit SMILES (with `atom_labels` for abbreviated prosthetic groups, ligands, residues) and step through the elementary sequence (activation, substrate turnover, resting-state regeneration).

## 1. Geometry, Stereochemistry & Residue Identity Invariants

Read `references/mechanism_arrow_geometry.md` for Bézier equations, glyph exclusion radii (r_glyph), double-bond normal clearance (0.24 cm), amino acid residue SMILES templates.

1. **Orientation & Kekulé (`--auto-rotate`, `scripts/rotation_solver.py`)**: pass `--auto-rotate` (CLI) or `"auto_rotate": true` (JSON/YAML) to solve 12-angle ChemDraw/IUPAC reactant orientations and MCS minimum-RMSD product alignment. `render_mechanism.py` auto-selects the arrow-consistent Kekulé contributor on aromatic reactants, preserves post-arrow Kekulé bond orders on aromatic products, and aligns product rings via 2D O(2) Procrustes over `CompareAny` MCS so rings (e.g. NAD⁺ ↔ NADH) never mirror-flip.
2. **Explicit H (`add_h`), dummy labels (`atom_labels`), amino acid identity gate**: pass `add_h: {"r1": parent_atom_idx}` when an arrow starts/ends on a C–H or heteroatom–H bond; omit `"side"` on short intramolecular proton transfers so `compute_attack_bezier` picks the direct interior arc. Provide `atom_labels: {atom_idx: "Label"}` for dummy attachments (`*`). **Identity gate**: `verify_mechanism_with_electron_graph` enforces that a molecule whose `name`/`atom_labels` names a canonical amino acid uses its authentic functional group (e.g. `*c1cnc[nH]1` / `*c1c[nH+]c[nH]1` His, `*CC(=O)[O-]` / `*C(=O)[O-]` Asp/Glu, `*CS` / `*C[S-]` Cys, `*CO` Ser, `*CC[NH3+]` Lys; all 20 in the reference).
3. **Clearances & exterior ring sectors**: bond-cleavage arrows keep 0.24 cm normal offset from double bonds (0.14 cm single bonds). Inward curvature toward a ring center is prohibited unless **both** bonds belong to that ring; exocyclic shifts stay in the open exterior sector. Inspect `[AUDIT]` lines from `render_mechanism.py` every run; CLI runs with `strict_audit=True` and exits non-zero on any bond/glyph/arrow-to-arrow clearance failure.

## 2. Guides & Executables

| Guide (`references/`) | Read when… |
|---|---|
| `mechanism_json_recipes.md` | Authoring JSON/YAML specs; 5 arrow types (`attack`, `bond_cleave`, `bond_to_bond`, `bond_to_atom`, `lone_pair_to_bond`); 1e fishhooks (`"electrons": 1`); multi-step cascades (`"steps": [...]`); catalytic cycles (`"mode": "catalytic_cycle"`); `compile_clean_reaction` API |
| `mechanism_arrow_geometry.md` | Bézier geometry, `--auto-rotate`, `add_h`, amino acid identity-gate SMILES |
| `atom_conservation_and_smarts_verification.md` | Stoichiometry (`verify_atom_conservation.py`); intramolecular Reaction SMARTS; auto curved arrows from atom-mapped SMILES (`ReactionVerifierEngine.solve_arrows_from_mapped_smiles`); `ElectronGraph` (`strict_lewis=True`, Tier 4 Bredt's rule); 6-tier `ReactionSMARTSValidator` |
| `reaction_catalog_100.md` | Any of the 100 named organic reaction mechanisms / SMILES templates |

| Script (`scripts/`, run via `uv run`) | Purpose |
|---|---|
| `render_mechanism.py` | Mechanism JSON/YAML → 300 DPI PNG via RDKit + LaTeX/TikZ (`--rxn-json`, `--rxn-yaml`, `--out-dir`, `--auto-rotate`) |
| `reaction_to_cdxml.py` | ACS 1996 ChemDraw `.cdxml` single/multi-step schemes (`--json`, `--output`) |
| `verify_atom_conservation.py` | Stoichiometry, heavy-atom balance (ΔC = 0), ring count changes (`--precursor`, `--product`, `--byproducts "2*H2O"`, `--strict-hydrogen`) |
| `reaction_smarts.py` | Generate/validate (6-tier)/convert Reaction SMARTS (`--smarts`, `--intramolecular`, `--make-intramolecular`, `--list-templates`) |
| `electron_graph.py` | Graph-theoretic verification + electron-pushing engine: Dugundji–Ugi auto arrows (`solve_arrows_from_mapped_smiles`), `strict_lewis=True` dipolar normalization, stereochemistry (spectator retention, sp² planarization, SN2 inversion/retention/racemization, prochiral sp²/sp³ → sp³ `Re`/`Si` and `R`/`S` stereogenesis, alkene E/Z, Bredt's rule S = x + y + z < 7) |
| `prochirality.py` | sp³ (`pro-R`/`pro-S`) and sp² (`Re`/`Si`) prochirality; topicity (`homotopic`, `enantiotopic`, `diastereotopic`); fast-exchange ¹H/¹³C NMR symmetry classes (`achiral_classes_by_element`); stereogenesis validation (`--smiles`, `--precursor`, `--product`, `--chiral-catalyst`) |
| `rotation_solver.py` | Multi-objective reactant orientation + MCS product alignment |
| `eln_reaction_table.py` | Stoichiometric ELN reagent tables (equivalents, masses, volumes, limiting reagent, theoretical yield) |
| `build_gallery.py` | Interactive HTML gallery of rendered mechanisms (`reactions_data.py`, `reaction_specs_100.py`: 100-reaction DB + arrow coordinates) |

## 3. Essential Recipes

**A. Intramolecular cyclization** — JSON: `{"id": "lactonization", "r1": {"smi": "[O-:1]CCC[C:2](=O)[Cl:3]"}, "p1": {"smi": "O=C1CCCO1"}, "cond": {"top": "Et3N, THF", "bottom": "-Cl-"}, "arrows": [{"type": "attack", "src": ["r1", ":1"], "tgt": ["r1", ":2"]}, {"type": "bond_cleave", "mol": "r1", "bond": [":2", ":3"], "tgt": ":3"}]}`, then `uv run scripts/render_mechanism.py --rxn-json scratch/cyclization.json --out-dir ./images --auto-rotate`.

**B. Intramolecular Reaction SMARTS parentheses rule**: top-level dots (`.`) define separate reactant molecules (`GetNumReactantTemplates() > 1`). For an **intramolecular ring closure on one bifunctional precursor**, group disconnected reacting groups inside outer parentheses — ❌ `[C:1](=[O:2])[OH].[N;H1:3]>>[C:1](=[O:2])[N:3]` (intermolecular dimerization trap) vs ✅ `([C:1](=[O:2])[OH].[N;H1:3])>>[C:1](=[O:2])[N:3]`. Verify: `uv run scripts/reaction_smarts.py --smarts "<SMARTS>" --intramolecular`.

**C. Atom conservation, NMR symmetry & stereogenesis**: always verify ΔC = 0, heavy-atom conservation, fast-exchange stereotopic ¹H/¹³C NMR classes (`achiral_classes_by_element`, assuming rapid single-bond rotation, one diastereomeric state), and stereogenesis validity (reject false `@`/`@@` on homotopic centers; check `pro-R`/`pro-S` or `Re`/`Si`) before finalizing a transformation. Never rely on `Chem.CanonicalRankAtoms` alone for ¹H NMR peak counts on cyclic/chiral molecules — it fails to split diastereotopic –CH₂– protons on the same carbon even with 3D coordinates:

```bash
uv run scripts/verify_atom_conservation.py --precursor "<PRECURSOR_SMILES>" --product "<PRODUCT_SMILES>" --reaction-type amide --macrocycle-size 12
uv run scripts/prochirality.py --smiles "<SMILES>"
uv run scripts/prochirality.py --precursor "<PRECURSOR_SMILES>" --product "<PRODUCT_SMILES>"
```

## 4. Visual Deliverable Protocol

1. Compile (`render_mechanism.py`), verify zero `[AUDIT]` collisions, embed the mechanism PNG in the markdown report artifact via absolute path (`![Reaction Mechanism](/abs/path/to/reaction_diagram.png)`).
2. Synthesize mechanism analyses, atom-conservation audits, and precedent citations into a markdown summary in the output directory.
