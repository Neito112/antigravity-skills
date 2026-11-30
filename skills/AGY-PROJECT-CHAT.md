# agy CLI — Tạo project kèm đoạn chat

## Kết luận: CÓ

`agy` tạo project mới + mở session/conversation gắn trong project đó bằng 1 lệnh. Không có lệnh riêng kiểu `agy project create` — tạo project và tạo conversation gắn liền với lúc khởi động session.

## Lệnh

| Lệnh | Tác dụng |
|---|---|
| `agy --new-project` | Tạo project mới + mở session ngay trong project đó |
| `agy --project=<id-hoac-ten>` | Mở session gắn vào project đã có |
| `agy` | Mở session trong project mặc định |
| `agy --new-project --add-dir <repo> --print "<brief>"` | Tự động hoàn toàn: project mới + gắn thư mục + chạy 1 prompt headless |
| `agy --conversation <id>` / `agy -c` | Resume conversation cụ thể / gần nhất |
| `agy -p "<prompt>"` / `agy -i -p "<prompt>"` | Chạy 1 prompt headless / chạy prompt rồi tiếp tục tương tác |
| Trong TUI: `/fork <project_id>` | Copy conversation hiện tại sang project khác |
| Trong TUI: `/resume`, `/projects` | Chọn conversation cũ / liệt kê-tạo-đổi project |
| Trong TUI: `/clear` (= `/new`) | Conversation mới trong cùng project |

## Công thức

```bash
cd <thu-muc-du-an> && agy --new-project --add-dir . -p "<prompt khoi tao>"
```

Mở lại sau đó:

```bash
agy --project <id-hoac-ten>
```

Làm trong IDE thay vì CLI: bấm **New Project** ở sidebar Antigravity rồi gõ prompt — tương đương, nhưng không tự động hoá được.

## Lưu ý

| Lưu ý | Chi tiết |
|---|---|
| Cần login trước | Google OAuth qua trình duyệt, lần đầu bắt buộc tương tác; không có API key. Headless chỉ chạy được khi đã login sẵn |
| `--new-project` làm đầy sidebar | Mỗi lần chạy tạo 1 project vĩnh viễn trong `~/.gemini/config/projects/` (desktop app dùng chung). Chỉ dùng khi cần project mới thật, đừng dùng cho chạy 1 prompt lẻ |
| Không đặt tên project qua flag | `--new-project` không nhận tên (chưa xác minh cách khác — chạy `agy --help` trên máy thật để chốt) |
| Không có lệnh tạo chat độc lập | Conversation được tạo ngầm khi session/prompt bắt đầu |
| Headless bị auto-deny quyền ghi | Chạy `-p` mà thao tác cần xin quyền (ghi file, chạy lệnh ngoài sandbox) thì bị từ chối tự động; dùng `--sandbox` hoặc `--dangerously-skip-permissions` |
| Phiên bản trôi nhanh | Flag/model thay đổi theo version; đối chiếu `agy --help` trên máy thật |

## Cài agy

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash   # → ~/.local/bin/agy
```

## Nguồn

- Docs chính thức: https://antigravity.google/docs/projects?tab=cli
- Skill `agy` (v1.0.16): https://github.com/kodicw/abode/blob/HEAD/agent-skills/agy/SKILL.md
- Skill `antigravity_cli` (v1.3.5, đã kiểm chứng `agy --help`): https://github.com/grapeot/ai-agent-cli-skill/blob/HEAD/skills/antigravity_cli.md
