---
name: mcp-cadcraft
description: Điều khiển bộ ArtCraft qua MCP headless (CADCraft vẽ 2D + dim + DXF/DWG, GridCraft bảng tính, PhotoCraft raster, VectorCraft vector). Dùng khi user yêu cầu làm việc với app ArtCraft đã cài trên máy. Chạy bằng `<app>-cli mcp`, không cần mở GUI.
---

# MCP ArtCraft (CADCraft / GridCraft / PhotoCraft / VectorCraft)

## Cài đặt

Không cần cài thêm — app ArtCraft tự ship MCP. Chạy headless bằng CLI (stdio):

| App | Lệnh MCP | Tool | Lệnh CLI |
|---|---|---|---|
| CADCraft (vẽ 2D kiểu AutoCAD) | `cadcraft-cli mcp` | 12 tool | 449 lệnh |
| GridCraft (bảng tính kiểu Excel) | `gridcraft-cli mcp` | 22 tool | 364 lệnh |
| PhotoCraft (raster kiểu Photoshop) | `photocraft-cli mcp` | 26 tool | 953 lệnh |
| VectorCraft (vector kiểu Illustrator) | `vectorcraft-cli mcp --headless` | 33 tool | 906 lệnh |

- Transport: stdio. Headless thật — không cần mở GUI app.
- Nguồn: getartcraft.com/apps. Plugin DSH: github.com/lznnnnn1998/dsh-artcraft.
- Bản tham chiếu: 0.16.0.

## Khả năng chính (CADCraft)

| Nhóm | Nội dung |
|---|---|
| Vẽ 2D | Line, polyline, circle, arc, text, hatch |
| Dim | Ghi kích thước (dimension) |
| File | Đọc/ghi DXF/DWG |
| Tổ chức | Layer, block |

## Quy tắc tiết kiệm token

- CADCraft đã có dim + DXF/DWG sẵn — dùng thẳng, không cần cài MCP CAD khác cho việc 2D.
- Chỉ đọc selection/vùng cần làm, không dump toàn bộ bản vẽ.
- Dùng `--compact` / mode gọn nếu CLI hỗ trợ; gọi `describe_command` chỉ cho 1–2 lệnh cần biết tham số, không gọi `list_commands` toàn bộ.
