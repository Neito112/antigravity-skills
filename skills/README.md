# Skills

Bộ skill Antigravity, viết lại gọn để tiết kiệm token. Ngắn, chỉ giữ lệnh và quy tắc cốt lõi.

## Cài đặt

Xem `INSTALL.md`. Tóm tắt: chạy `skills/install.sh` (macOS/Linux) hoặc `skills/install.ps1` (Windows). Hoặc đưa repo này cho `agy` và bảo nó làm theo `INSTALL.md`.

Mở lại Antigravity để nạp skill mới.

## Danh sách skill (32)

### Global (3)

| Skill | Dùng khi |
|---|---|
| antigravity-gemini-extension | Tiện ích mở rộng Gemini cho Antigravity |
| frontend-design | Thiết kế giao diện |
| ponytail | Sửa tối thiểu đúng chỗ, không làm thừa |

### Superpowers (15)

| Skill | Dùng khi |
|---|---|
| brainstorming | Khám phá ý tưởng, hỏi làm rõ trước khi làm |
| diagnosing-superpowers | Chẩn đoán vấn đề (Superpowers) |
| dispatching-parallel-agents | Chia việc cho nhiều agent chạy song song |
| executing-plans | Thực thi kế hoạch |
| finishing-a-development-branch | Hoàn tất nhánh phát triển |
| receiving-code-review | Nhận và xử lý review code |
| requesting-code-review | Yêu cầu review code |
| subagent-driven-development | Phát triển theo hướng subagent |
| systematic-debugging | Gỡ lỗi có hệ thống |
| test-driven-development | Viết test trước, code sau (TDD) |
| using-git-worktrees | Dùng git worktree |
| using-superpowers | Hướng dẫn dùng bộ Superpowers |
| verification-before-completion | Kiểm chứng lại trước khi kết luận xong |
| writing-plans | Viết kế hoạch (biến ý mơ hồ thành kế hoạch) |
| writing-skills | Viết skill mới |

### Caveman (14 — đã ghép từ 22)

| Skill | Dùng khi |
|---|---|
| cavecrew | Nhóm làm việc Caveman |
| caveman | Chế độ Caveman: ngắn gọn, tiết kiệm token |
| caveman-commit | Commit theo chuẩn Caveman |
| caveman-compress | Nén nội dung/context |
| caveman-explore | Khám phá, tìm hiểu |
| caveman-help | Trợ giúp Caveman |
| caveman-review | Review code |
| investigate-first | Tìm hiểu trước khi làm, thay vì đoán |
| lean-build | Build tối giản |
| megacave | Chế độ Caveman mở rộng |
| migration | Di chuyển/đổi chỗ |
| safe-refactor | Sửa cấu trúc an toàn |
| surgical-patch | Vá nhỏ, chính xác |
| ultracave | Chế độ Caveman tối đa |

## Đã gỡ khỏi bộ này

- **chemistry** (14 skill) — thừa, không dùng.
- **8 skill Caveman chỉ chạy với Caveman Cloud** — verify-and-stop, caveman-discover, caveman-evidence-review, caveman-learn, caveman-manage, caveman-optimize, caveman-setup, caveman-stats (cần Cloud CLI + tài khoản).
- **8 skill MCP CAD/3D** (mcp-3dsmax, mcp-blender, mcp-cadcraft, mcp-freecad, mcp-fusion360, mcp-rhino, mcp-sketchup, mcp-zwcad) — đã thay bằng plugin MCP trong `plugins/mcp/` (xem `PLUGINS.md` ở root repo).
