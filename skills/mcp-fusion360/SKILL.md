---
name: mcp-fusion360
description: Điều khiển Fusion 360 qua MCP (sketch kèm dimension/constraint, extrude/revolve/loft, assembly, CAM/G-code, export). Dùng khi user yêu cầu làm việc trong Fusion 360. MCP chính: fusion360-mcp-server.
---

# MCP Fusion 360

## Cài đặt (chọn 1)

| MCP | Repo | Lệnh |
|---|---|---|
| fusion360-mcp-server (khuyên dùng) | github.com/faust-machines/fusion360-mcp-server (PyPI `fusion360-mcp-server`) | `claude mcp add fusion360 -- uvx fusion360-mcp-server --mode socket` + cài add-in |
| FusionMCP (fozzfut) | github.com/fozzfut/FusionMCP | Copy add-in vào thư mục AddIns → client nối `http://localhost:7432` |

- Transport: stdio → TCP :9876 tới add-in (fusion360-mcp-server) / HTTP :7432 (FusionMCP, add-in tự làm HTTP server, token `FUSION_MCP_TOKEN`).
- fusion360-mcp-server: 93 tool, beta, đơn vị cm nội bộ. FusionMCP: ~80 lệnh, không cần MCP server riêng.
- Add-in chạy trên main thread của Fusion 360.

## Khả năng chính

| Nhóm | Nội dung |
|---|---|
| Sketch | Sketch kèm dimension/constraint |
| 3D | Extrude, revolve, loft, fillet, chamfer, thread |
| Assembly | Lắp ráp |
| CAM | CAM / G-code |
| Export | Export file |
| Code | `execute_script` |

## Quy tắc tiết kiệm token

- Nhớ đơn vị cm nội bộ của fusion360-mcp-server — đổi đơn vị trước khi ghi số, tránh sửa lại.
- Chỉ đọc sketch/body cần làm; không dump toàn bộ design.
- Gom sketch + feature liên quan thành ít lần gọi thay vì gọi rời rạc.
