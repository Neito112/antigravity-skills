# Cài bộ skill

## Cho agy tự cài (đưa repo này cho agy)

Mở repo này trong Antigravity (hoặc `agy` với thư mục repo), rồi gửi prompt này:

```
Cai bo skill trong thu muc skills/ theo file skills/INSTALL.md, khong hoi lai.
```

`agy` sẽ đọc file này và chạy script cài. Xong mở lại Antigravity để nạp skill mới.

## Cài tay (1 lệnh)

```bash
# macOS / Linux
bash skills/install.sh

# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File skills/install.ps1
```

## Script làm gì

1. Copy toàn bộ thư mục skill trong `skills/` (thư mục nào có `SKILL.md`) vào `~/.gemini/config/skills/<ten-skill>` (Windows: `%USERPROFILE%\.gemini\config\skills\<ten-skill>`).
2. Skill cũ cùng tên thì ghi đè (xóa thư mục cũ rồi copy mới).
3. Không đụng bất kỳ file nào khác.

## Kiểm tra

```bash
ls ~/.gemini/config/skills/   # macOS / Linux
dir $env:USERPROFILE\.gemini\config\skills\   # Windows PowerShell
```

Thấy đủ tên skill trong `README.md` là xong. Mở lại Antigravity để nạp.

## Lưu ý

- Skill `mcp-*` chỉ là hướng dẫn — vẫn cần cài MCP server theo lệnh trong từng file `mcp-<app>/SKILL.md` (xem bảng map ở `MCP-CAD-3D.md`).
- Skill `antigravity-sync` có daemon nút Syn riêng — làm theo `antigravity-sync/SKILL.md` sau khi copy.
- Cần `agy` thì cài: `curl -fsSL https://antigravity.google/cli/install.sh | bash`
