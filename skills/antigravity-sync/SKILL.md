---
name: antigravity-sync
description: Backup and restore the entire Antigravity system (~/.gemini config, skills, plugins, projects, conversations, brain, knowledge, MCP configs) to/from a private GitHub repository, and manage the topbar "Syn" button daemon.
---

# Antigravity System Backup & Sync (`antigravity-sync`)

Syncs the whole Antigravity environment (`~/.gemini/config`, `~/.gemini/antigravity`, `~/.gemini/antigravity-cli`, `~/.gemini/antigravity-ide`) with private GitHub repo `antigravity-system-backup`.

- **resolve / ensure_git_repo**: inspect linked GitHub account (`gh`) for an existing private backup repo (default name, `antigravity-sync-backup` topic, description, backup naming) and reuse it; create a new `--private` repo only if none exists.
- **sync**: pull before push; 2-way non-destructive merge (union + newer-mtime-wins); skip active SQLite WAL locks; retry concurrent pushes.
- **backup**: mirror data into `~/.gemini/antigravity-sync-repo`; exclude transient caches/logs/binaries/`node_modules`/locked `.db-wal`; gzip-chunk files > 45 MB (GitHub 100 MB limit); commit + push.
- **restore**: clone/pull backup repo, reassemble chunked files, snapshot existing `config.json`, restore skills, plugins, conversations, brain artifacts, settings to `~/.gemini/`.
- **Topbar "Syn" button** (`daemon/syn_topbar_daemon.js`): CDP (`DevToolsActivePort`) injects native **"Syn"** button on the topbar (`[data-testid="pane-titlebar-toolbar"]`).

```bash
python ~/.gemini/config/skills/antigravity-sync/scripts/sync_engine.py resolve --json
python ~/.gemini/config/skills/antigravity-sync/scripts/sync_engine.py sync
python ~/.gemini/config/skills/antigravity-sync/scripts/sync_engine.py backup
python ~/.gemini/config/skills/antigravity-sync/scripts/sync_engine.py restore --remote-url https://github.com/<USER>/antigravity-system-backup.git
powershell -ExecutionPolicy Bypass -File ~/.gemini/config/skills/antigravity-sync/scripts/install-win.ps1  # Windows: install/restart "Syn" button
bash ~/.gemini/config/skills/antigravity-sync/scripts/install-unix.sh                                      # macOS/Linux
```

**Other drive:** `python ~/.gemini/config/skills/antigravity-sync/scripts/sync_engine.py set-location --path <duong-dan-luu-tru>` — `~/.gemini/antigravity-sync-repo` stays a junction/symlink to it. Run before first sync on a new machine.
