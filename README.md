# Neovim configuration

Cấu hình Neovim tối ưu cho macOS, Bash, WSL2 và Linux. Neovim là editor chính; Vim mặc định của hệ điều hành không được sử dụng.

## Tính năng chính

- Lazy.nvim quản lý plugin và `lazy-lock.json` khóa phiên bản plugin.
- LSP cho Lua, Python, YAML, JavaScript, HTML, JSON, Bash, Docker và C/C++.
- Completion, snippets, Treesitter, formatter và diagnostics.
- Formatter dùng Conform: Stylua, Black, Isort, Clang-format, Prettier, Yamlfmt và Shfmt.
- Git với Fugitive, Gitsigns và Telescope.
- Markdown preview trong Neovim hoặc trình duyệt.
- Debug ưu tiên C/C++ và Python bằng DAP, Codelldb và Debugpy.
- Neo-tree, Telescope, terminal và Trouble.

Danh sách plugin: [PLUGINS.md](PLUGINS.md). Hướng dẫn phím tắt: [NVIM_GUIDE.md](NVIM_GUIDE.md).

## macOS (branch `macos`)

```bash
brew install neovim ripgrep fd fzf jq
mkdir -p "$HOME/.config"
git clone -b macos git@github.com:nulldoot2k/nvim.git "$HOME/.config/nvim"
nvim
```

Clipboard trên macOS dùng sẵn `pbcopy/pbpaste`. Lần đầu mở Neovim, Lazy sẽ cài plugin theo `lazy-lock.json`. Kiểm tra bằng `:checkhealth` và `:Lazy`.

Trong Terminal macOS, bật `Use Option as Meta key` tại `Terminal → Settings → Profiles → Keyboard` để dùng `Option` như `Alt` trong Neovim. Trong Neo-tree, `Option + H` bật/tắt file ẩn.

## Cần cài nhiều không?

Không cần cài thủ công từng plugin. Sau khi mở Neovim, Lazy tự cài plugin theo `lazy-lock.json`.

Chỉ cần chuẩn bị:

1. Neovim 0.12.6 trở lên.
2. Git, curl, tar, unzip và ripgrep.
3. `fd` để Telescope tìm file nhanh hơn.
4. `tree-sitter` CLI 0.26.1 trở lên để cập nhật parser.
5. Node.js/npm để Mason cài một số LSP và formatter.
6. Python 3 để dùng Pyright/Debugpy.
7. C/C++ compiler nếu muốn build và debug C/C++.

LuaRocks và Go không cần cài cho cấu hình hiện tại.

## Linux và WSL2

Các lệnh dưới đây dùng Bash trên Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y git curl wget unzip tar ripgrep fd-find \
  python3 python3-venv python3-pip npm gcc g++ clang tmux

mkdir -p "$HOME/.local/bin"
ln -sfn /usr/bin/fdfind "$HOME/.local/bin/fd"
```

`nvim-treesitter` bản mới dùng `tree-sitter` CLI để build parser. Cài binary chính thức nhẹ hơn việc kéo thêm một bộ toolchain biên dịch:

```bash
mkdir -p /tmp/tree-sitter-cli
curl -fL -o /tmp/tree-sitter-cli/tree-sitter.zip \
  https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.2/tree-sitter-cli-linux-x64.zip
unzip -oq /tmp/tree-sitter-cli/tree-sitter.zip -d /tmp/tree-sitter-cli
install -m 0755 /tmp/tree-sitter-cli/tree-sitter "$HOME/.local/bin/tree-sitter"
tree-sitter --version
```

### Cài Neovim 0.12.6

Nếu repository Linux cung cấp Neovim quá cũ, dùng release chính thức:

```bash
mkdir -p "$HOME/.local/libexec/nvim-0.12.6" "$HOME/.local/bin"
curl -fL -o /tmp/nvim-linux-x86_64.tar.gz \
  https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-x86_64.tar.gz
tar -xzf /tmp/nvim-linux-x86_64.tar.gz \
  --strip-components=1 -C "$HOME/.local/libexec/nvim-0.12.6"
ln -sfn "$HOME/.local/libexec/nvim-0.12.6/bin/nvim" "$HOME/.local/bin/nvim"
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
nvim --version
```

### Clone cấu hình

```bash
mkdir -p "$HOME/.config"
git clone https://github.com/nulldoot2k/neovim-m1.git "$HOME/.config/nvim"
nvim
```

Nếu đã có cấu hình cũ, sao lưu trước:

```bash
mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup.$(date +%Y%m%d-%H%M%S)"
git clone https://github.com/nulldoot2k/neovim-m1.git "$HOME/.config/nvim"
nvim
```

### WSL2

Trong PowerShell:

```powershell
wsl --update
wsl -d Ubuntu-24.04
```

Sau đó chạy các lệnh Linux bên trong WSL. Cấu hình WSL nằm ở `/home/<user>/.config/nvim`. Không trộn cấu hình Windows native với cấu hình WSL vì mỗi môi trường có PATH và binary riêng.

## Windows native

Mở PowerShell hoặc Windows Terminal:

```powershell
winget install Neovim.Neovim
winget install Git.Git
winget install BurntSushi.ripgrep.MSVC
```

Clone vào thư mục Windows của Neovim:

```powershell
git clone https://github.com/nulldoot2k/neovim-m1.git "$env:LOCALAPPDATA\nvim"
nvim
```

Đường dẫn cấu hình Windows là `C:\Users\<user>\AppData\Local\nvim`. Nếu dùng Scoop, có thể cài thêm `fd`, `nodejs`, `python`, `gcc` và `make`.

## Lần chạy đầu tiên

Mở Neovim:

```bash
nvim
```

Lazy sẽ cài plugin từ lockfile. Nếu cần đồng bộ thủ công:

```vim
:Lazy sync
```

Cài LSP, formatter và debug adapter qua Mason:

```vim
:MasonInstall lua-language-server pyright yaml-language-server html-lsp clangd bash-language-server dockerfile-language-server json-lsp
:MasonInstall stylua black isort clang-format prettier yamlfmt shfmt
:MasonInstall codelldb debugpy
```

> Cấu hình không tự tải LSP lúc startup để giữ Neovim nhanh. Bước `:MasonInstall` chỉ cần chạy một lần trên mỗi máy.

Kiểm tra:

```vim
:checkhealth
:Lazy
:Mason
:LspInfo
:ConformInfo
```

## Cập nhật và lock plugin

```vim
:Lazy update
:Lazy lock
```

Sau đó commit lockfile:

```bash
git add lazy-lock.json
git commit -m "chore: update plugin lockfile"
git push
```

`lazy-lock.json` phải được commit lên Git để máy khác clone repo và dùng đúng commit plugin.

### Khi nâng cấp Neovim

Không chỉ thay binary Neovim. Sau mỗi lần nâng major/minor:

1. Kiểm tra phiên bản bằng `nvim --version`.
2. Chạy `:Lazy sync` để cập nhật plugin tương thích.
3. Chạy TSUpdate để cập nhật parser theo query của plugin. Nếu parser báo lỗi ABI/query, rebuild bằng TSInstall! language (ví dụ TSInstall! vim).
4. Chạy `:checkhealth`.
5. Mở thử một file Lua, Markdown và file trong Neo-tree trước khi commit.

Neovim 0.12 dùng API Treesitter mới, nên cấu hình này dùng branch `main` của `nvim-treesitter` và cần `tree-sitter` CLI.

## Xử lý lỗi thường gặp

### Neovim vẫn là Vim cũ

```bash
command -v nvim
nvim --version
```

Đảm bảo `$HOME/.local/bin` đứng trước PATH cũ. Trong WSL, không dùng nhầm `nvim.exe` của Windows.

### LSP không chạy

```vim
:set filetype?
:LspInfo
:Mason
```

Nếu server chưa có, chạy lại `:MasonInstall` với package tương ứng.

### Formatter không chạy

```vim
:ConformInfo
:set filetype?
```

Phím format là `Space f`.

### Markdown preview trình duyệt bị lỗi

```vim
:Lazy sync
:checkhealth
```

Preview trong Neovim dùng render-markdown.nvim; preview trình duyệt dùng markdown-preview.nvim.

## Tham khảo

- [Neovim releases](https://github.com/neovim/neovim/releases)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [Mason.nvim](https://github.com/mason-org/mason.nvim)
- [Conform.nvim](https://github.com/stevearc/conform.nvim)
- [nvim-dap](https://github.com/mfussenegger/nvim-dap)

## AI coding assistant (local, no API key required)

This configuration integrates CodeCompanion with local Ollama. The plugin is open source, and Ollama runs the model on your machine, so no OpenAI or Gemini API key is required.

### Install Ollama and a model

Install Ollama from https://ollama.com, then pull a model:

~~~bash
ollama pull qwen3:8b
ollama list
~~~

Ollama should be running at http://localhost:11434. If Neovim runs in WSL while Ollama runs on Windows and the connection fails, set OLLAMA_HOST to an address reachable from WSL.

The default model is qwen3:8b. Change it in lua/plugins/ai.lua if needed. Agent workflows work best with models that support tool calling.

### Keymaps

| Key | Action |
|---|---|
| Space ai | Toggle AI chat |
| Space ac | Open a new chat; in Visual mode, send the selection |
| Space ae | Inline AI edit |
| Space aa | Open AI actions |

Check the plugin:

~~~vim
:checkhealth codecompanion
:CodeCompanionChat
~~~

Neovim still starts normally if Ollama or the model is not installed; only the AI commands will report that Ollama is unavailable.

## AI chat local

Neovim có CodeCompanion kết nối Ollama local với model qwen3:4b. Không cần API key.

Bố cục mặc định:

    ┌──────────────────┬──────────────────────────────────────────────┬──────────────┐
    │ treesitter       │                  code chính                  │   chatAI     │
    └──────────────────┴──────────────────────────────────────────────┴──────────────┘

Phím tắt:

- Space ai: bật/tắt chatAI bên phải.
- Thanh tiêu đề chat có [ ] để phóng to/thu nhỏ và × để đóng bằng chuột.
- Chat mặc định rộng khoảng 32% màn hình; Shift-h/l/j/k để resize cửa sổ hiện tại.
- Space ac: tạo chat mới.
- Space ar: khôi phục conversation đã lưu.
- Space ae: AI chỉnh sửa code.
- Space aa: Action Palette.
- Space as: mở Ollama monitor ở giữa màn hình; chỉ xem, tự refresh mỗi giây và tự đóng khi mất focus.
- Khi đang xử lý: hiện processing; hoàn tất: done; về Normal nhấn q để stop, hoặc nhấn Ctrl-c ngay khi đang nhập; g4 để cancel tool.
- Space am trong chat: phóng to toàn màn hình; nhấn lại để thu nhỏ về panel bên phải.
- Space am ngoài chat: bật/tắt Aerial Outline.

Conversation tự động lưu tại ~/.local/share/nvim/codecompanion/sessions/, có thể xóa thủ công để dọn dung lượng. Khi nhiều Neovim cùng dùng AI, Ollama được dùng chung; chỉ instance cuối cùng mới dừng server do Neovim tự khởi động.
