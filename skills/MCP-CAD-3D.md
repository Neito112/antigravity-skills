# Bảng map MCP → App (CAD/3D)

Nhìn phát biết ngay MCP nào điều khiển app nào. Chi tiết từng MCP xem `SKILL.md` trong thư mục `mcp-<app>/`.

## MCP → App

| MCP | App | Repo | Lệnh chạy |
|---|---|---|---|
| blendmcp | Blender 3.0+ | github.com/owenpkent/blendmcp | `uvx blendmcp` + `blendmcp install-addon` |
| mcp-for-blender | Blender 3.0+ | github.com/ahujasid/mcp-for-blender | `uvx mcp-for-blender setup` |
| zwcad-mcp | ZWCAD 2D + Mechanical (Win) | github.com/yanyoo2000/ZWCAD-MCP | `npx -y zwcad-mcp` |
| zwcad-platform | ZWCAD (Win) | Jerri-Z/ZWCAD-MCP | `install.bat` → `.venv\Scripts\python.exe server.py` |
| 3dsmax-mcp | 3ds Max 2023–2027 (Win) | github.com/cl0nazepamm/3dsmax-mcp | `3dsmax-mcp-2.0.1-Setup.exe` |
| CADCraft | CADCraft (ArtCraft) | getartcraft.com/apps | `cadcraft-cli mcp` |
| GridCraft | GridCraft (ArtCraft) | getartcraft.com/apps | `gridcraft-cli mcp` |
| PhotoCraft | PhotoCraft (ArtCraft) | getartcraft.com/apps | `photocraft-cli mcp` |
| VectorCraft | VectorCraft (ArtCraft) | getartcraft.com/apps | `vectorcraft-cli mcp --headless` |
| CADPilot | FreeCAD 1.x | github.com/LBurny/cadpilot | `uvx cadpilot` + addon trong FreeCAD |
| sketchup-mcp | SketchUp 2023 (Win) | github.com/2ez4gcx/sketchup-mcp | Kéo `.mcpb` vào Claude Desktop |
| sketchup-mcp2 | SketchUp | github.com/zinin/sketchup-mcp2 | `uvx sketchup-mcp2` + extension `.rbz` |
| RhinoMCP | Rhino 8.20+ (Win/Mac) | github.com/jingcheng-chen/rhinomcp | `uvx rhinomcp@latest` + gõ `mcpstart` trong Rhino |
| fusion360-mcp-server | Fusion 360 | github.com/faust-machines/fusion360-mcp-server | `uvx fusion360-mcp-server --mode socket` |
| FusionMCP | Fusion 360 | github.com/fozzfut/FusionMCP | Add-in → `http://localhost:7432` |

## Chọn nhanh

| Nhu cầu | Chọn |
|---|---|
| Vẽ + dim 2D trong ZWCAD | zwcad-mcp (41 tool, có dim) |
| Model 3D nội thất/kiến trúc trong Blender | mcp-for-blender hoặc blendmcp |
| 3ds Max | 3dsmax-mcp (cài Setup.exe 2.0.1, restart Max, kiểm tra bridge) |
| CAD tham số/kỹ thuật miễn phí | CADPilot + FreeCAD |
| SketchUp (có tiếng Việt) | sketchup-mcp |
| Rhino + Grasshopper | RhinoMCP |
| Fusion 360 | fusion360-mcp-server |
| App ArtCraft đã có sẵn | Dùng thẳng `<app>-cli mcp` |

## Lưu ý

- Đã đọc repo/README trực tiếp (30/11/2026): blendmcp, mcp-for-blender, zwcad-mcp, 3dsmax-mcp, CADCraft/GridCraft/PhotoCraft/VectorCraft, CADPilot, sketchup-mcp, sketchup-mcp2, RhinoMCP, fusion360-mcp-server, FusionMCP.
- Chưa mở repo trực tiếp (chỉ từ search snippet): Blender AI Control MCP, zwcad-platform, CAD-MCP (AutoCAD/GstarCAD/ZWCAD), freecad-mcp, cad_mcp, GOLEM-3DMCP, zw3d-mcp.
- Không có MCP chính thức từ Autodesk cho AutoCAD; không tìm thấy MCP chính hãng cho Revit.
- Phiên bản trôi nhanh — đối chiếu lại repo trước khi cài.

## agy tạo project + chat được không? — CÓ

Xem `AGY-PROJECT-CHAT.md`. Ngắn gọn: `agy --new-project --add-dir <repo> --print "<brief>"`.
