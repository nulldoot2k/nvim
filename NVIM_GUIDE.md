# Neovim Guide

Cấu hình này dùng Neovim 0.12.6 + Lazy.nvim. Phím leader mặc định là **Space**.

Sau khi cài mới hoặc cập nhật nvim-treesitter, chạy lệnh TSUpdate; nếu gặp lỗi Invalid node type, dùng TSInstall! language để rebuild parser.

## 1. Quy tắc cơ bản

| Phím | Công dụng |
|---|---|
| `i` | Vào chế độ soạn thảo |
| `Esc` | Về Normal mode |
| `jk` hoặc `kj` | Thoát Insert mode |
| `u` | Undo |
| `r` | Redo |
| `Space w` | Lưu file |
| `Space h` | Xóa highlight tìm kiếm |
| q | Đóng file hiện tại; giữ chat/panel khác. Trong chat: stop hoặc đóng chat |
| `Space qq` | Thoát toàn bộ Neovim |
| `Space rr` | Reload options và keymaps |
| `Space c` | Chọn nhiều colorscheme và màu nền |

## 2. Cửa sổ và panel

| Phím | Công dụng |
|---|---|
| `Ctrl-h/j/k/l` | Di chuyển giữa các cửa sổ |
| `Shift-h/j/k/l` | Thu nhỏ/kéo giãn cửa sổ |
| `H/J/K/L` | Kéo giãn cửa sổ trong Normal mode |
| `|` | Tạo panel dọc |
| `\\` | Tạo panel ngang |
| `Tab` / `Shift-Tab` | Chuyển buffer kế tiếp/trước đó |

Trong Neo-tree:

- `w`: mở file vào panel hiện tại.
- `s`: mở file bằng window picker; khi có nhiều panel, chọn ký tự màu tương ứng như `F`, `J`, `D`.
- `Alt-h` / `Option-h` trên macOS: bật/tắt file ẩn.
- `Ctrl-b`: bật/tắt Neo-tree.
- `Ctrl-n`: tạo file mới trong thư mục của file hiện tại; nhập tên rồi Enter để mở, Esc để hủy.
- `Space bf`: mở danh sách buffer dạng float.

## 3. Tìm kiếm với Telescope

| Phím | Công dụng |
|---|---|
| `Ctrl-p` | Tìm file |
| `Space tg` | Tìm nội dung toàn project |
| `Space tc` | Tìm commit |
| `Space tb` | Tìm branch |
| `Space ts` | Git status dạng picker |
| `Space tf` | Tìm file đang được Git quản lý |

## 4. Git và GitHub

### Fugitive

| Phím | Công dụng |
|---|---|
| `Space gg` | Mở giao diện Git status |
| `Space gs` | Git status |
| `Space gc` | Tạo commit |
| `Space gl` | Lịch sử commit toàn repository |
| `Space gF` | Lịch sử của file hiện tại |
| `Space gB` | Blame toàn bộ file |
| `Space gd` | Diff dạng vertical split |
| `Space gm` | Mở merge tool |
| `Space go` | Mở file/dòng hiện tại trên GitHub |

Các lệnh hữu ích:

- `:Git status`: trạng thái repository.
- `:Git log`: lịch sử commit.
- `:Git diff`: thay đổi chưa commit.
- `:Git branch`: branch hiện tại.
- `:Git remote -v`: xem remote GitHub.
- `:GBrowse`: mở vị trí hiện tại trên GitHub.

### Gitsigns

| Phím | Công dụng |
|---|---|
| `Space gb` | Bật/tắt author và commit ở cuối từng dòng |
| `Space gL` | Xem author/commit của dòng hiện tại |
| `Space gp` | Preview hunk thay đổi |
| `Space gD` | Diff file hiện tại |
| `Space gS` | Stage hunk |
| `Space gU` | Unstage hunk |

Các ký hiệu ở cột trái:

- `┃`: dòng được thêm hoặc sửa.
- `_`: dòng bị xóa.
- `~`: thay đổi có cả xóa và sửa.
- `┆`: file chưa được track.

Remote SSH vẫn dùng được. Ví dụ:

`@text
git@github.com:user/repo.git
`@

`lazy-lock.json` nên được commit lên Git. Khi clone trên máy mới, Lazy sẽ dùng lockfile để cài đúng commit plugin đã khóa; không nên thêm file này vào `.gitignore`.

Neovim chuyển nó thành:

`@text
https://github.com/user/repo
`@

SSH alias riêng như `github.com-personal` cũng đã được cấu hình để trỏ về GitHub.

## 5. LSP

LSP cung cấp hiểu biết ngôn ngữ: go-to-definition, hover, rename, diagnostics và format.

| Phím | Công dụng |
|---|---|
| `gh` | Hover tài liệu/symbol |
| `gi` | Đi tới implementation |
| `gr` | Tìm references |
| `Space rn` | Rename symbol |
| `Space ca` | Code action |
| `Space f` | Format file |
| `Space e` | Hiện diagnostic tại vị trí |
| `[d` / `]d` | Diagnostic trước/sau |
| `Space q` | Danh sách diagnostics |
| `Space k` | Signature help |

LSP hiện được cấu hình cho các nhóm chính:

- Lua
- Go
- Python
- C/C++
- YAML
- JSON
- JavaScript
- HTML/CSS
- Bash/Shell
- Dockerfile
- Markdown

Muốn LSP hoạt động, language server tương ứng phải được cài trong Mason.
LSP không tự tải lúc mở Neovim để giữ startup nhanh. Cài thủ công bằng `:MasonInstall <package>`.

## 6. Formatter

`Space f` gọi Conform trước, sau đó fallback về LSP nếu cần. Formatter được quản lý qua Mason:

| Ngôn ngữ | Formatter |
|---|---|
| Lua | stylua |
| Python | black, isort |
| C/C++ | clang-format |
| JavaScript/JSON/Markdown | prettier |
| YAML | yamlfmt |
| Bash | shfmt |

Nếu báo `no matching language servers`, file đó chưa có formatter/LSP phù hợp hoặc filetype chưa được nhận dạng đúng. Kiểm tra bằng:

`@vim
:set filetype?
:LspInfo
:Mason
`@

## 7. Markdown

| Phím | Công dụng |
|---|---|
| `Space m p` | Mở/đóng preview Markdown trong panel Neovim |
| `Alt-m` | Mở preview Markdown trên trình duyệt |
| `Alt-Shift-m` | Dừng preview trên trình duyệt |

Preview trong Neovim dùng render-markdown, không cần Node/npm. Preview trình duyệt dùng markdown-preview.nvim với binary dựng sẵn.

## 8. Terminal

Terminal console là một panel độc lập ở phía dưới vùng editor. Mỗi terminal
là một session riêng, hiển thị thành tab theo ID (`1`, `2`, `3`...). Các nút
`[+]`, `[↕]`, `[×]`, `[×all]` trên thanh `TERMINAL` có thể click ở mọi mode.

| Phím | Công dụng |
|---|---|
| `Ctrl-j` (Normal mode) | Bật/tắt Terminal console phía dưới panel code |
| `Space tn` | Tạo terminal session mới và chuyển sang session đó |
| `Ctrl-]` (Normal hoặc Terminal mode) | Phóng to terminal toàn vùng editor; bấm lại để khôi phục |
| `Ctrl-x` (Normal mode) | Kill terminal session hiện tại; session khác vẫn giữ nguyên |
| `Space t A` (Normal mode) | Kill toàn bộ terminal sessions và đóng panel |
| `Ctrl-d` hoặc lệnh `exit` trong terminal | Kết thúc/kill session hiện tại; nếu còn session khác thì panel vẫn mở |
| `Esc` hoặc `jk` | Thoát Terminal mode về Normal mode |
| `Click tab 1/2/3...` | Chuyển sang đúng terminal session |
| `Click [+]` | Tạo session mới |
| `Click [↕]` | Phóng to/thu nhỏ terminal |
| `Click [×]` | Kill session hiện tại |
| `Click [×all]` | Kill toàn bộ sessions và đóng panel |
| `Ctrl-a` rồi `[` | Phím tmux; được giữ nguyên, không bị Neovim chiếm |

Khi một session bị xóa, ID còn trống nhỏ nhất sẽ được dùng cho session mới.
Ví dụ đang có `1, 3, 4`, bấm `+` sẽ tạo session `2`. Các session còn lại
không bị đổi ID.

## 9. Debug C/C++ và Python

| Phím | Công dụng |
|---|---|
| `Space db` | Bật/tắt breakpoint |
| `Space dc` | Bắt đầu hoặc tiếp tục debug |
| `Space dx` | Dừng debug |
| `Space do` | Step over |
| `Space di` | Step into |
| `Space du` | Bật/tắt debug UI |

Debug được tối ưu trước cho C/C++ và Python. C/C++ dùng `codelldb` hoặc `gdb`; Python dùng `debugpy`.
DAP chỉ được nạp khi bấm phím debug, không làm chậm startup Neovim.

### Thêm ngôn ngữ debug mới

1. Tìm tên adapter trong Mason: mở `:Mason`, tìm adapter tương ứng.
2. Cài adapter, ví dụ:

`@vim
:MasonInstall delve
:MasonInstall js-debug-adapter
`@

3. Kiểm tra filetype bằng `:set filetype?`.
4. Nếu adapter có cấu hình mặc định, thêm package vào `mason-nvim-dap` hoặc plugin DAP riêng của ngôn ngữ.
5. Thêm cấu hình launch trong `.vscode/launch.json` của project nếu cần.
6. Đặt breakpoint bằng `Space db`, chạy bằng `Space dc`, xem UI bằng `Space du`.

Các adapter thường dùng:

| Ngôn ngữ | Mason adapter |
|---|---|
| Go | `delve` |
| C#/.NET | `netcoredbg` |

Nếu chưa biết adapter nào phù hợp, chạy `:Mason` và tra tên trên registry. Không cần chuyển plugin debug sang startup; giữ lazy-load để Neovim vẫn nhẹ.

## 10. Các lệnh kiểm tra nhanh

`@vim
:checkhealth
:Lazy
:Lazy sync
:Mason
:LspInfo
:ConformInfo
:messages
:verbose map <key>
`@

Ví dụ kiểm tra mapping:

`@vim
:verbose map <Space>gb
:verbose map s
`@

`:verbose map` cho biết mapping được định nghĩa từ file nào.

## 11. Reload an toàn

- Reload nhẹ options/keymaps: `Space rr`.
- Sau khi thêm plugin hoặc dependency: thoát Neovim rồi mở lại.
- Nếu plugin chưa được cài: chạy `:Lazy sync`.
- Không nên chạy `:source init.lua` nhiều lần vì có thể tạo autocmd/mapping trùng.

## 12. Cấu trúc cấu hình

`@text
~/.config/nvim/
├── init.lua                 # file khởi động
├── lua/options.lua          # option chung
├── lua/keymaps.lua          # keymap lõi
├── lua/plugins/             # cấu hình từng plugin
├── lazy-lock.json           # khóa phiên bản plugin
├── README.md                # hướng dẫn tổng quan
├── PLUGINS.md               # danh sách plugin
└── NVIM_GUIDE.md            # tài liệu tra cứu này
`@

## 13. Bố cục và sử dụng AI

Bố cục mặc định khi dùng CodeCompanion:

    ┌──────────────────┬──────────────────────────────────────────────┬──────────────┐
    │ treesitter       │                  code chính                  │   chatAI     │
    │                  │                                              │   panel      │
    └──────────────────┴──────────────────────────────────────────────┴──────────────┘

- Space ai: bật/tắt panel chatAI bên phải.
- Trên thanh tiêu đề chat có nút [ ] để phóng to/thu nhỏ và × để đóng bằng chuột.
- Space ac: tạo conversation mới.
- Space ar: mở danh sách conversation đã lưu.
- Space ae: yêu cầu AI chỉnh sửa code.
- Space aa: mở Action Palette của AI.
- Space as: mở hộp Ollama monitor ở giữa màn hình; chỉ xem, tự refresh mỗi giây và tự đóng khi mất focus.
- Trong chat, Ctrl-s hoặc Enter gửi câu hỏi; q dừng request đang chạy, hoặc đóng chat khi đã idle.
- Khi đang xử lý: hiện Ollama: processing...; hoàn tất: Ollama: done; lỗi: Ollama: error.
- Space am trong chat: phóng to toàn màn hình; nhấn lại để thu nhỏ về panel bên phải.
- Space am ngoài chat: bật/tắt Aerial Outline; chọn heading hoặc symbol để nhảy tới dòng đó.
- Trong chat, về Normal rồi nhấn q để stop request; nếu đang nhập, nhấn Ctrl-c. Nhấn g4 để cancel tool đang chờ.

CodeCompanion dùng Ollama local với model qwen3:4b, không cần API key. Ollama chỉ được khởi động khi dùng AI; nếu có nhiều Neovim cùng dùng AI, chúng dùng chung một server. Khi Neovim cuối cùng đóng, server do Neovim khởi động sẽ được dừng.

### Context cho AI

    Giải thích file hiện tại: #{buffer}
    Phân tích lỗi LSP: #{diagnostics}
    Đọc và sửa file: @{files}
    Cho agent xử lý task: @{agent}

### Lưu và khôi phục conversation

Conversation được autosave sau khi AI trả lời và tiếp tục cập nhật:

    ~/.local/share/nvim/codecompanion/sessions/

Có thể khôi phục bằng Space ar hoặc gõ /resume trong chat. Muốn dọn conversation cũ, xóa các file trong thư mục sessions. Conversation rỗng hoặc chưa có phản hồi sẽ không tạo session.

