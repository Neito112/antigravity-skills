---
name: mcp-rhino
description: Điều khiển Rhino qua MCP (tạo hình NURBS/solid, boolean, layer, viewport capture, điều khiển Grasshopper). Dùng khi user yêu cầu làm việc trong Rhino / Grasshopper. MCP chính: RhinoMCP.
---

# MCP Rhino

## Cài đặt

| MCP | Repo | Lệnh |
|---|---|---|
| RhinoMCP (khuyên dùng) | github.com/jingcheng-chen/rhinomcp (PyPI `rhinomcp`) | Cài plugin `rhinomcp` qua Package Manager → `claude mcp add rhino -- uvx rhinomcp@latest` → gõ `mcpstart` trong Rhino |

- Transport: stdio → TCP tới plugin trong Rhino.
- Rhino 8.20+ (Win/Mac, .NET 8). Plugin + server cập nhật riêng.
- Có kèm Claude plugin marketplace + agent `rhino-modeler`.

## Khả năng chính

| Nhóm | Nội dung |
|---|---|
| Hình học | Tạo hình NURBS/solid, boolean |
| Tổ chức | Layer |
| Xem | Viewport capture |
| Grasshopper | Tìm component, nối dây, chỉnh slider |
| Code | Chạy RhinoScript / C# |

## Quy tắc tiết kiệm token

- Điều khiển Grasshopper bằng slider/component có sẵn thay vì dựng lại definition.
- Chỉ đọc layer/object cần làm; không dump toàn bộ document.
- Chụp viewport ở độ phân giải vừa đủ, không chụp sau mỗi thao tác nhỏ.
