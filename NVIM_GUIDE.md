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
| `q` | Đóng cửa sổ hiện tại |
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
- `Alt-h`: bật/tắt file ẩn.
- `Ctrl-n`: mở Neo-tree.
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

| Phím | Công dụng |
|---|---|
| `Ctrl-\\` | Terminal float |
| `F5` | Terminal horizontal |
| `Esc` hoặc `jk` | Thoát terminal mode về Normal mode |
| `Ctrl-h/j/k/l` | Di chuyển từ terminal sang panel khác |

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

