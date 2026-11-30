---
name: pubchem-database
description: >
  Query PubChem, search by name/CID/SMILES, retrieve properties, similarity/substructure searches, bioactivity, for cheminformatics. Use when a user asks about a specific chemical, drug, or molecule.
metadata:
  publisher: google
---

# PubChem Database

## Prerequisites

1. **`uv`**: read the `uv` skill; ensure `uv` is installed and on PATH.
2. **License notice**: if `.licenses/pubchem_database_LICENSE.txt` does not exist in the workspace root, (1) prominently notify the user to check terms at https://pubchem.ncbi.nlm.nih.gov/docs/citation-guidelines and https://pubchem.ncbi.nlm.nih.gov/docs/pug-rest, then (2) create the file recording the notification text and timestamp.

## Core Rules

- **Use the wrapper**: ALWAYS run the provided helper scripts to query the database, never access it directly. Scripts enforce the required rate limit gracefully.
- Read the generated JSON output file; process it with `jq` or code.
- **Verify facts**: ALWAYS verify information from memory with a database query if the user asks for a specific fact checkable in PubChem. Do not rely solely on internal knowledge.
- If this skill is used, mention it in the output.

## Capabilities

All queries run via `uv run scripts/pubchem_api.py <subcommand> … --output result.json`.

| # | Subcommand | Purpose | Example |
|---|---|---|---|
| 1 | `resolve` | Name or InChI → CID, SMILES, InChIKey | `resolve --name "ibuprofen" --output result.json` (or `--inchi "InChI=1S/C3/c1-3-2/i1+1"`) |
| 2 | `properties` | Computed properties (MolecularWeight, XLogP, TPSA, …) | `properties --cid 2244 --output result.json` |
| 3 | `synonyms` | Alternative and brand names | `synonyms --cid 2244 --output result.json` |
| 4 | `safety` | GHS hazard statements and handling precautions (PUG-View) | `safety --cid 2244 --output result.json` |
| 5 | `pharmacology` | FDA pharmacology, mechanism of action, therapeutic uses (PUG-View) | `pharmacology --cid 2244 --output result.json` |
| 6 | `view` | Any PUG-View heading (e.g. 'Geometry', 'Crystal Structures') | `view --cid 3939 --heading "Crystal Structures" --output result.json` |
| 7 | `image` | 2D structure image (returns a Markdown image link) | `image --cid 2244 --output result.json` |
| 8 | `similarity` / `substructure` | Molecules similar to a SMILES, or containing a substructure | `similarity --smiles "CC(=O)OC1=CC=CC=C1C(=O)O" --output result.json`; `substructure --smiles "C1=CC=CC=C1" --output result.json` |
| 9 | `assays` | BioAssay & target interactions (genes/proteins a chemical interacts with) | `assays --cid 2244 --output result.json` |
| 10 | `xrefs` | Cross-referenced identifiers for a CID (e.g. PatentID, PubMedID) | `xrefs --cid 2244 --type "PatentID" --output result.json` |
| 11 | `range` | CIDs within a property range. Features: `molecular_weight`, `heavy_atom_count`, `xlogp`, `tpsa`, `h_bond_donor_count`, `h_bond_acceptor_count`, `rotatable_bond_count`, `exact_mass`, `monoisotopic_mass`, `complexity` | `range --feature molecular_weight --min 400.0 --max 400.05 --output result.json` |
| 12 | `query` | Raw PUG-REST path | `query --path "compound/cid/2244/xrefs/PatentID/JSON" --output result.json` |

## Fallback Search Strategies

If direct resolution by name or formula fails (e.g. complex compounds, specific ions): search for the parent/neutral molecule (for ions/salts); deconstruct complex formulas and search major components or ligands; use substructure or similarity search if you have (or can generate) a SMILES for a component.

## Complex Queries

- **Custom/complex queries**: read [references/endpoints.md](references/endpoints.md) to construct raw PUG-REST URLs.
- **Multi-step tasks** (e.g. drug discovery pipelines): follow the checklists in [references/workflows.md](references/workflows.md).
