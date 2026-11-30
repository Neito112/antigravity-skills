---
name: mcp-zwcad
description: Điều khiển ZWCAD qua MCP (vẽ, ghi kích thước/dim, layer, block, khung tên, BOM). Dùng khi user yêu cầu vẽ/dim trong ZWCAD, làm việc với file DWG. MCP chính: zwcad-mcp (yanyoo2000).
---

# MCP ZWCAD

## Cài đặt (chọn 1)

| MCP | Repo | Lệnh |
|---|---|---|
| zwcad-mcp (khuyên dùng) | github.com/yanyoo2000/ZWCAD-MCP (npm/PyPI `zwcad-mcp`) | `claude mcp add zwcad-mcp -- npx -y zwcad-mcp` (hoặc `uvx zwcad-mcp`) |
| zwcad-platform (dự phòng) | Jerri-Z/ZWCAD-MCP | Giải nén → `install.bat` → chạy `.venv\Scripts\python.exe server.py` |

- Transport: stdio (Node launcher → Python COM). Windows-only. Cần ZWCAD đang mở + 1 file DWG.
- Yêu cầu: Python 3.10+, Node 18+. zwcad-mcp có bản offline zip (tự mang Python).
- Telemetry mặc định BẬT ở zwcad-mcp — tắt bằng `TELEMETRY=0`.

## Khả năng chính (zwcad-mcp, 41 tool)

| Nhóm | Tool tiêu biểu |
|---|---|
| Vẽ | Line, polyline, circle, arc, hatch, text |
| Dim | Ghi kích thước (dimension), annotation |
| Tổ chức | Layer, block, style, khung tên |
| BOM | Xuất bảng khối lượng/vật liệu |
| Chẩn đoán | `zwcad_diagnose` — kiểm tra trạng thái ZWCAD/COM |

## Quy tắc tiết kiệm token

- Chỉ đọc selection (vật thể đang chọn) thay vì toàn bộ bản vẽ khi xác định chủ thể cần dim/vẽ.
- Dim gắn vào cấu kiện đang thiết kế theo hệ layer/màu của template (vd: vách nét xanh NetCat), không dim theo cái nổi bật nhất mắt.
- Không dump toàn bộ entity của DWG; chỉ query layer/vùng cần làm.
