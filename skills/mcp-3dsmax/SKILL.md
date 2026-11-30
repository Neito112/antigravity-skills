---
name: mcp-3dsmax
description: Điều khiển 3ds Max qua MCP (scene, object, vật liệu, modifier, render, tyFlow/Forest Pack/RailClone). Dùng khi user yêu cầu làm việc trong 3ds Max. MCP: 3dsmax-mcp (cl0nazepamm).
---

# MCP 3ds Max

## Cài đặt

| MCP | Repo | Lệnh |
|---|---|---|
| 3dsmax-mcp v2.0.1 | github.com/cl0nazepamm/3dsmax-mcp | Chạy `3dsmax-mcp-2.0.1-Setup.exe` (kèm Python 3.13+). Hoặc: `git clone` → `uv sync` → `uv run python install.py` |

- Transport: stdio → named pipe → plugin GUP C++ trong Max (fallback TCP :8765 MAXScript).
- Hỗ trợ 3ds Max 2023–2027 (Windows). Max cũ hơn chỉ còn fallback MAXScript; Max 2028 chưa hỗ trợ.
- Bắt buộc: đóng Max + client trước khi cài, mở lại Max sau khi cài (plugin `.gup` chỉ nạp khi Max khởi động).

## Khả năng chính

| Nhóm | Nội dung |
|---|---|
| Scene/object | Tạo/sửa/xóa object, transform, đặt tên |
| Vật liệu/modifier | Material, modifier, controller |
| Viewport/render | Điều khiển viewport, render |
| Plugin | tyFlow, Forest Pack, RailClone |
| Tool | v1.x: ~115–160 tool. v2.0: 1 tool Python duy nhất (`mx` API) |

## Sửa lỗi thường gặp

| Lỗi | Cách sửa |
|---|---|
| Tool lỗi kết nối / named pipe không ai nghe | Chưa restart 3ds Max sau khi cài — đóng Max rồi mở lại, kiểm tra `get_bridge_status` |
| Antigravity không thấy tool | `install.py` chỉ ghi vào Gemini CLI (`%USERPROFILE%\.gemini\settings.json`), KHÔNG ghi `%USERPROFILE%\.gemini\config\mcp_config.json` — copy entry MCP sang `mcp_config.json` tay |
| Client/config cũ gọi tên tool cũ lỗi | v2.0 thay ~160 tool bằng 1 tool `mx` — dùng config v2.0 |
| Lỗi import `mcp` 2.0 | v1.5.1 yêu cầu `mcp[cli] >=1.0.0,<2.0.0`; đừng để `uv sync` kéo mcp 2.x |

## Quy tắc tiết kiệm token

- Gọi `get_bridge_status` trước để chắc bridge đang chạy, tránh gọi tool mù.
- Dùng tool chuyên biệt; chỉ chạy MAXScript/Python khi không có tool sẵn.
- Không dump toàn bộ scene; chỉ đọc object/layer cần làm.
