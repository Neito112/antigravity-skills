---
name: mcp-blender
description: Điều khiển Blender qua MCP (tạo/sửa object, vật liệu, chạy Python, chụp viewport). Dùng khi user yêu cầu làm việc trong Blender, render, model 3D nội thất/kiến trúc. Chọn blendmcp (fork không telemetry) hoặc mcp-for-blender (repo gốc).
---

# MCP Blender

## Cài đặt (chọn 1)

| MCP | Repo | Lệnh |
|---|---|---|
| blendmcp (khuyên dùng, không telemetry) | github.com/owenpkent/blendmcp (PyPI `blendmcp` 1.4.4) | `uvx blendmcp` rồi `blendmcp install-addon` |
| mcp-for-blender (repo gốc) | github.com/ahujasid/mcp-for-blender (PyPI `mcp-for-blender` 2.3.0) | `uvx mcp-for-blender setup` hoặc `claude mcp add blender uvx mcp-for-blender` |

- Transport: stdio → socket tới addon trong Blender. Blender 3.0+ (đã test 4.5 LTS, 5.2).
- Bắt buộc: bật addon BlendMCP trong Blender, bấm Connect. Addon tự chạy server khi mở Blender.

## Khả năng chính

| Nhóm | Tool tiêu biểu |
|---|---|
| Scene/object | Tạo/sửa/xóa object, transform, đặt tên |
| Vật liệu | Tạo/sửa material, gán vật liệu |
| Code | `execute_blender_code` — chạy Python tùy ý trong Blender |
| Xem | Screenshot viewport, xem scene |
| Asset | PolyHaven / Sketchfab / Hyper3D (blendmcp) |

## Quy tắc tiết kiệm token

- Chỉ gọi `execute_blender_code` với đoạn code ngắn, làm 1 việc/lần; không dump toàn bộ scene.
- Chụp viewport ở độ phân giải vừa đủ, không chụp liên tục sau mỗi thao tác nhỏ.
- Dùng tool chuyên biệt thay vì chạy Python dài khi có sẵn.
