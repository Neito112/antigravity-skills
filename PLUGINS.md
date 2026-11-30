# Manifest plugin — bộ Antigravity chuẩn

## Plugin MCP (8 — chỉ giữ plugin + MCP, KHÔNG nạp skill)

Mỗi plugin dưới đây chỉ dùng MCP (tool điều khiển phần mềm), không nạp skill để tiết kiệm token. Cài bằng cách copy thư mục plugin vào `~/.gemini/config/plugins/` (không copy thư mục `skills/` bên trong, nếu có).

| Plugin | Marketplace / ID | MCP | Để làm gì |
|---|---|---|---|
| flutter | antigravity-plugins-official/plugin/flutter | dart-mcp-server | Điều khiển Flutter/Dart (TarotDesk) |
| data-agent-kit-plugin | antigravity-plugins-official/plugin/data-agent-kit-plugin | dak-* | Data agent kit |
| freecad-mcp | (plugin MCP) | freecad | Điều khiển FreeCAD (CAD) |
| blender-interior-render | (plugin MCP) | blender | Điều khiển Blender (nội thất/render) |
| gemini-api | antigravity-plugins-official/plugin/gemini-api | gemini-api | Gọi Gemini API |
| tavily | antigravity-plugins-partners/plugin/tavily | tavily | Tìm kiếm web (nghiên cứu) |
| science | antigravity-plugins-official/plugin/science | science | Công cụ khoa học |
| structural-biology | antigravity-plugins-official/plugin/structural-biology | structural-biology | Sinh học cấu trúc (+ sidecar biomolecular_structure_viewer) |

5 plugin marketplace (data-agent-kit-plugin, flutter, gemini-api, structural-biology, tavily) cần đăng ký trong `~/.gemini/config/config.json` (mục `plugins`). 3 plugin còn lại (science, blender-interior-render, freecad-mcp) nạp qua thư mục plugin.

Kèm theo trong repo: mỗi thư mục `plugins/mcp/<tên>/` có `plugin.json` + `mcp_config.json` gốc.

## Plugin quan sát quota (1)

| Plugin | Để làm gì | Cách bật |
|---|---|---|
| usage-monitor | Quan sát quota + tốc độ (panel 4 tab: Live Overview, Usage Statistics, Call Details...) | Copy vào `~/.gemini/config/plugins/`, rồi trong Antigravity: Customizations → Installed → bật `usage-monitor` → khởi động lại Antigravity 1 lần |

## Plugin đồng bộ/backup (1 — giữ riêng, không tính là skill)

| Plugin | Repo | Để làm gì |
|---|---|---|
| antigravity-sync ("syn") | https://github.com/Neito112/antigravity-sync-skill | Đồng bộ/backup toàn bộ dữ liệu Antigravity (giữ lịch sử tin nhắn) lên repo riêng; nút "Syn" trên topbar |

Cài theo hướng dẫn trong repo của plugin. Thư mục `plugins/antigravity-sync/` trong repo này chứa SKILL.md + scripts của plugin.
