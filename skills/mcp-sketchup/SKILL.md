---
name: mcp-sketchup
description: Điều khiển SketchUp qua MCP (tạo component, transform, vật liệu, scene, export, đo bóc khối lượng theo tag/phòng). Dùng khi user yêu cầu làm việc trong SketchUp. MCP chính: sketchup-mcp (2ez4gcx, có README tiếng Việt).
---

# MCP SketchUp

## Cài đặt (chọn 1)

| MCP | Repo | Lệnh |
|---|---|---|
| sketchup-mcp (khuyên dùng, có tiếng Việt) | github.com/2ez4gcx/sketchup-mcp (v1.7.0) | Kéo file `.mcpb` vào Claude Desktop; Claude Code: `node C:/Tools/sketchup-mcp/server/index.mjs` |
| sketchup-mcp2 | github.com/zinin/sketchup-mcp2 (PyPI `sketchup-mcp2`) | `uvx sketchup-mcp2` + cài extension `.rbz` trong SketchUp, Start Server |

- Transport: stdio → bridge Ruby / TCP :9876 tới extension.
- SketchUp 2023 (Windows). Đơn vị: mm. SketchUp đơn luồng.
- sketchup-mcp: 36 tool, có access token. sketchup-mcp2: cần token auth, có screenshot viewport (2026+), `eval_ruby`.

## Khả năng chính (sketchup-mcp)

| Nhóm | Nội dung |
|---|---|
| Modeling | Tạo component (cube/cylinder/cone/sphere), transform |
| Đo bóc | Đo bóc khối lượng theo tag/phòng |
| Vật liệu/scene | Vật liệu, scene, export |
| Code | `run_ruby` — chạy Ruby tùy ý |

## Quy tắc tiết kiệm token

- Mỗi sửa = 1 bước Undo — gom các sửa liên quan thành 1 lần gọi thay vì sửa lắt nhắt.
- Chỉ đọc component/tag cần làm; không dump toàn bộ model.
- Đo bóc theo tag/phòng thay vì đếm thủ công từng thực thể.
