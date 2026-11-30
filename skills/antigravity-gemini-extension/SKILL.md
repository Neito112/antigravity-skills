---
name: antigravity-gemini-extension
description: Unified Antigravity Topbar Gemini Hub supporting 3 engines — Gemini Web (Direct Chrome CDP), Gemini CLI (OAuth), and Gemini API (AI Studio Key) — with account switching, model selection, and two-way shared history coordination.
---

# Unified Gemini Hub (Web + CLI + API)

**Gemini Web** (`gemini.google.com` via Direct Chrome CDP — 2026 bottom-composer pill, **4 Neon**, **4 Hydrogen**, **Tự động**, **Cấp độ tư duy**: `Thấp`/`Trung bình`/`Cao`), **Gemini CLI** (`@google/gemini-cli` via OAuth + custom model & thinking override), **Gemini API** (AI Studio key — `gemini-4-neon`, `gemini-4-hydrogen`, `gemini-4-carbon`, `gemini-4-argon`, `gemini-3.8-flash`, Gemma 4). From topbar or CLI, with automatic active-chat detection and two-way shared history.

## Locations

- Manager CLI: `<thu-muc-du-an>\cli\gemini_cli_manager.js`
- Web CDP Bridge: `<thu-muc-du-an>\cli\gemini_web_cdp.js`
- MCP Server (`gemini-web`): `<thu-muc-du-an>\cli\gemini_mcp_server.js` (in `~/.gemini/config/mcp_config.json`)
- OpenAI-Compatible Proxy (`http://127.0.0.1:8778/v1`): `<thu-muc-du-an>\cli\gemini_openai_proxy.js`
- Profiles & Keys (gitignored): `<thu-muc-du-an>\profiles\<profileId>\`
- Shared History Log: `~/.gemini/antigravity/brain/<conversationId>/shared_gemini_cli_history.md`
- Topbar CDP Daemon: `~/.gemini/config/skills/antigravity-gemini-extension/daemon/bridge_topbar_daemon.js`

## MCP Tools (`gemini-web`)

- `gemini_web_ask` — single-turn (`prompt`, opt `model`, `thinking_level`, `engine`, `sync_history`)
- `gemini_web_chat` — multi-turn (`prompt`, opt `new_chat`, `model`, `thinking_level`, `engine`)
- `gemini_web_account_info` — account status, Web CDP connection, available models, OpenAI proxy URL
- `gemini_web_switch` — switch `engine`, `profile_id`, `model`, `thinking_level`
- `gemini_web_open` — launch isolated Chrome CDP (`gemini.google.com`) or scan live Web models (`scan_models: true`)
- `gemini_web_new_chat` — fresh thread

## CLI

```powershell
$MGR = "<thu-muc-du-an>\cli\gemini_cli_manager.js"
node $MGR --status        # status across CLI, Web CDP, API engines
node $MGR --engine web    # switch engine: web | cli | api
node $MGR --model "4 Neon"; node $MGR --thinking "Cao"
node $MGR --ask "Kiểm tra và sửa lỗi nếu có trong dự án"  # active engine, account, model, workdir, shared history
```

Notes: PowerShell blocks `.ps1` npm/gemini shims under restricted ExecutionPolicy — use `node $MGR` or `gemini.cmd`. Watchdog persistence across Antigravity updates: `ensure_daemons.py` (`hooks.json` `SessionStart`) + `AntigravityBridgeTopbarDaemon.vbs`.
