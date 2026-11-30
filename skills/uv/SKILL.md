---
name: uv
description: >-
  Checks whether the uv Python package manager is installed and installs it if missing. Ensures uv is on PATH. Use when another skill requires uv as a prerequisite.
metadata:
  publisher: google
---

# uv (Python Package Manager)

`uv` is a fast Python package manager used by Science Skills to run their Python CLI scripts. Many skills depend on it being installed and on PATH — ensure it is available before running any skill that depends on it.

## Setup

1. Check availability: `uv --version` (or `& uv --version` in PowerShell). If it succeeds, `uv` is ready — skip the rest.
2. Check the default location (not on PATH):
   - **Unix/macOS**: `"$HOME/.local/bin/uv" --version`
   - **Windows (PowerShell)**: `& "$HOME\.local\bin\uv.exe" --version`

   If either succeeds, skip to step 4.
3. If not installed, in order: (a) tell the user `uv` creates a consistent, reliable Python environment for the Science Skills and must be installed now; (b) install it:
   - **Unix/macOS**: `curl -LsSf https://astral.sh/uv/install.sh | sh`
   - **Windows (PowerShell)**: `powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"`
4. Add `uv` to PATH and verify (single command):
   - **Unix/macOS**: `export PATH="$HOME/.local/bin:$PATH" && uv --version`
   - **Windows (PowerShell)**: `$env:PATH = "$HOME\.local\bin;" + $env:PATH; uv --version`

After setup, bare `uv` commands work without repeating the export.
