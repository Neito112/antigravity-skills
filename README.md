# Bộ Antigravity chuẩn — tiết kiệm token, hiểu ý mơ hồ, quan sát quota

Bộ skill + plugin + tool đã chốt cho Antigravity. Mục tiêu: **tiết kiệm token** (chỉ giữ skill thật sự dùng), **hiểu ý tưởng mơ hồ** (skill tìm hiểu + lên kế hoạch trước khi làm), **quan sát quota** (usage-monitor).

## Bộ gồm những gì

| Nhóm | Số lượng | Thành phần |
|---|---|---|
| Skill global | 3 | antigravity-gemini-extension, ponytail, frontend-design |
| Skill Superpowers | 15 | brainstorming, diagnosing-superpowers, dispatching-parallel-agents, executing-plans, finishing-a-development-branch, receiving-code-review, requesting-code-review, subagent-driven-development, systematic-debugging, test-driven-development, using-git-worktrees, using-superpowers, verification-before-completion, writing-plans, writing-skills |
| Skill Caveman (đã ghép) | 14 | cavecrew, caveman, caveman-commit, caveman-compress, caveman-explore, caveman-help, caveman-review, investigate-first, lean-build, megacave, migration, safe-refactor, surgical-patch, ultracave |
| Plugin MCP (không nạp skill) | 8 | flutter, data-agent-kit-plugin, freecad-mcp, blender-interior-render, gemini-api, tavily, science, structural-biology |
| Quan sát quota | 1 | usage-monitor |
| Đồng bộ/backup (giữ riêng, không tính là skill) | 1 | antigravity-sync ("syn") |

Tổng: **32 skill** + 8 plugin MCP + usage-monitor + syn.

## Hiểu ý tưởng mơ hồ — skill nào làm việc đó

| Skill | Vai trò |
|---|---|
| brainstorming (Superpowers) | Khám phá ý tưởng, hỏi làm rõ trước khi làm |
| writing-plans (Superpowers) | Biến ý mơ hồ thành kế hoạch cụ thể |
| investigate-first (Caveman) | Tìm hiểu trước khi làm, thay vì đoán |
| caveman-explore (Caveman) | Khám phá codebase / bối cảnh để hiểu yêu cầu |
| verification-before-completion (Superpowers) | Kiểm lại kết quả có đúng ý người dùng không |
| ponytail (global) | Sửa tối thiểu đúng chỗ, không làm thừa |

## Không có trong bộ này (đã gỡ, không dùng)

- **chemistry** (14 skill) — thừa, không dùng.
- **8 skill Caveman chỉ chạy với Caveman Cloud** — verify-and-stop, caveman-discover, caveman-evidence-review, caveman-learn, caveman-manage, caveman-optimize, caveman-setup, caveman-stats (cần Cloud CLI + tài khoản, máy này không có). `caveman-discover` không phải skill hiểu yêu cầu — nó chỉ gắn nhãn workflow cho Caveman Cloud.
- **flutter_a11y agent** — đã xóa (gỡ mãi không mất, đi kèm plugin flutter).

## Cấu trúc repo

```
skills/              32 skill (mỗi skill 1 thư mục, có SKILL.md) — xem skills/README.md
  INSTALL.md         Hướng dẫn cài (agy tự làm được)
  install.sh / install.ps1  Script cài nhanh
plugins/
  mcp/               8 plugin MCP — mỗi plugin có plugin.json + mcp_config.json
  usage-monitor/     plugin quan sát quota (plugin.json + mcp_config.json)
  antigravity-sync/  plugin đồng bộ/backup "syn" (SKILL.md + scripts)
PLUGINS.md           Manifest chi tiết từng plugin + cách cài
```

## Cách cài

Xem `skills/INSTALL.md`. Tóm tắt: đưa repo này cho `agy` và bảo nó làm theo `skills/INSTALL.md`, hoặc chạy `skills/install.sh` (macOS/Linux) / `skills/install.ps1` (Windows).

**Plugin MCP** — copy thư mục plugin vào `~/.gemini/config/plugins/`, KHÔNG copy thư mục `skills/` bên trong (plugin MCP chỉ giữ plugin + MCP, không nạp skill để tiết kiệm token). Đăng ký plugin trong `~/.gemini/config/config.json` (mục `plugins`) nếu là plugin marketplace.

**usage-monitor** — copy vào `~/.gemini/config/plugins/`, rồi bật trong Antigravity: Customizations → Installed → bật `usage-monitor` → khởi động lại Antigravity 1 lần.

**antigravity-sync ("syn")** — plugin đồng bộ/backup riêng (repo: https://github.com/Neito112/antigravity-sync-skill). Cài theo hướng dẫn trong repo đó; nút "Syn" hiện trên topbar Antigravity.

Mở lại Antigravity để nạp bộ mới.
