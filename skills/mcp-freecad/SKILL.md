---
name: mcp-freecad
description: Điều khiển FreeCAD qua MCP (sketch có ràng buộc, parametric feature, lắp ráp, verify hình học, export STL/3MF/STEP). Dùng khi user yêu cầu CAD tham số/kỹ thuật miễn phí trong FreeCAD. MCP chính: CADPilot.
---

# MCP FreeCAD

## Cài đặt (chọn 1)

| MCP | Repo | Lệnh |
|---|---|---|
| CADPilot (khuyên dùng) | github.com/LBurny/cadpilot (PyPI `cadpilot`) | `uvx cadpilot` + cài addon CADPilot trong FreeCAD, bật RPC server |
| freecad-mcp (blwfish) | github.com/blwfish/freecad-mcp | Chạy `freecad_mcp_server.py` + addon AICopilot |
| cad_mcp (headless) | github.com/abhinavpathak9873/cad_mcp | `claude mcp add cad_mcp -- uv --directory <path> run server.py` (env `FREECADCMD`) |

- Transport: stdio → XML-RPC localhost :9875 (CADPilot) / Unix socket (freecad-mcp) / `freecadcmd` (cad_mcp).
- FreeCAD 1.x. CADPilot có tool `diagnose` tự kiểm tra lỗi.

## Khả năng chính (CADPilot)

| Nhóm | Nội dung |
|---|---|
| Sketch | Sketch có ràng buộc (constraint), dimension |
| Parametric | Feature tham số, extrude/revolve/loft |
| Lắp ráp | Joint, assembly |
| Verify | Kiểm tra hình học, mass, va chạm |
| Export | STL / 3MF / STEP |
| Code | `execute_code` có rollback |

## Quy tắc tiết kiệm token

- Dùng `diagnose` trước khi sửa lỗi mù.
- Chỉ đọc body/sketch cần làm; không dump toàn bộ topology.
- Export xong thì verify bằng file export, không đọc lại toàn bộ model.
