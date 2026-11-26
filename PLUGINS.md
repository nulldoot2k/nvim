# Neovim Plugins

Danh sách plugin đang được dùng trong cấu hình Neovim này.

## Quản lý plugin

| Plugin | Công dụng |
|---|---|
| `folke/lazy.nvim` | Plugin manager; cài đặt, lazy-load, cập nhật và khóa phiên bản plugin qua `lazy-lock.json`. |
| `williamboman/mason.nvim` | Cài đặt và quản lý language server, formatter, linter, debugger. |
| `williamboman/mason-lspconfig.nvim` | Kết nối Mason với `nvim-lspconfig`, hỗ trợ tự cài language server. |

## Giao diện

| Plugin | Công dụng |
|---|---|
| `catppuccin/nvim` | Theme màu Catppuccin cho giao diện Neovim. |
| `nvim-lualine/lualine.nvim` | Statusline hiển thị mode, file, Git, LSP và thông tin editor. |
| `akinsho/bufferline.nvim` | Hiển thị danh sách buffer dạng tab trên cùng cửa sổ. |
| `goolord/alpha-nvim` | Dashboard/start screen khi mở Neovim. |
| `nvim-tree/nvim-web-devicons` | Icon cho filetype và plugin giao diện. |

## Điều hướng và tìm kiếm

| Plugin | Công dụng |
|---|---|
| `nvim-neo-tree/neo-tree.nvim` | File tree, buffer tree và duyệt thư mục project. |
| `nvim-telescope/telescope.nvim` | Tìm file, grep nội dung, branch, commit và Git status. |
| `nvim-telescope/telescope-ui-select.nvim` | Hiển thị các lựa chọn của Telescope bằng giao diện dropdown. |
| `s1n7ax/nvim-window-picker` | Chọn nhanh cửa sổ đích khi mở file hoặc chuyển nội dung. |
| `stevearc/aerial.nvim` | Outline symbol của file; hỗ trợ điều hướng function, class và symbol. |

## Syntax và chỉnh sửa

| Plugin | Công dụng |
|---|---|
| `nvim-treesitter/nvim-treesitter` | Syntax highlighting, indent và phân tích cú pháp dựa trên parser. |
| `windwp/nvim-autopairs` | Tự động đóng cặp ngoặc, dấu nháy và ký tự tương ứng. |
| `numToStr/Comment.nvim` | Comment/uncomment dòng hoặc vùng code. |
| `booperlv/nvim-gomove` | Di chuyển dòng hoặc vùng chọn bằng phím tắt. |

## Completion và LSP

| Plugin | Công dụng |
|---|---|
| `neovim/nvim-lspconfig` | Cấu hình và khởi chạy language server cho Lua, Go, Python, YAML, TypeScript, HTML. |
| `hrsh7th/nvim-cmp` | Completion framework trong Neovim. |
| `hrsh7th/cmp-nvim-lsp` | Nguồn completion từ LSP. |
| `saadparwaiz1/cmp_luasnip` | Kết nối completion với LuaSnip. |
| `L3MON4D3/LuaSnip` | Snippet engine. |
| `onsails/lspkind.nvim` | Hiển thị icon và loại symbol trong completion menu. |
| `nvimtools/none-ls.nvim` | Dùng formatter, linter và completion bên ngoài như một LSP source. |
| `nvimtools/none-ls-extras.nvim` | Bổ sung source cho none-ls, hiện dùng cho ESLint. |
| `zbirenbaum/copilot.lua` | Tích hợp GitHub Copilot. |
| `zbirenbaum/copilot-cmp` | Đưa gợi ý Copilot vào completion menu của nvim-cmp. |

## Git và debugging

| Plugin | Công dụng |
|---|---|
| `tpope/vim-fugitive` | Làm việc với Git trực tiếp trong Neovim: status, commit, diff, merge. |
| `lewis6991/gitsigns.nvim` | Hiển thị Git signs ở sign column và hỗ trợ thao tác hunk. |
| `mfussenegger/nvim-dap` | Debug Adapter Protocol framework. |
| `leoluz/nvim-dap-go` | Cấu hình DAP cho Go. |
| `rcarriga/nvim-dap-ui` | Giao diện cửa sổ debug: scopes, breakpoints, stack và REPL. |
| `nvim-neotest/nvim-nio` | Thư viện async được nvim-dap-ui sử dụng. |

## Terminal, AWS và Markdown

| Plugin | Công dụng |
|---|---|
| `akinsho/toggleterm.nvim` | Mở terminal float hoặc horizontal ngay trong Neovim. |
| `MeanderingProgrammer/render-markdown.nvim` | Render Markdown trực tiếp trong Neovim; chỉ mở khi gọi preview, không cần Node/npm. |
| `sammaji/markdown-preview.nvim` | Preview Markdown trên trình duyệt khi cần; dùng binary dựng sẵn, không cần Node/npm. |
| `zuzmuz/nvimawscli` | Tiện ích thao tác AWS CLI trong Neovim. |

## Keymap chính

Các keymap được tập trung tại `lua/keymaps.lua`.

| Phím | Công dụng |
|---|---|
| `<C-p>` | Tìm file bằng Telescope. |
| `<C-n>` | Mở Neo-tree. |
| `<A-m>` trong Markdown | Mở preview Markdown trên trình duyệt. |
| `<leader>mp` | Toggle preview Markdown trong Neovim: mở/lần nữa để đóng. |
| `<C-\\>` | Mở terminal float. |
| `<F5>` | Mở terminal horizontal. |
| `<leader>` | Phím leader, mặc định là Space. |
| `<leader>rr` | Reload options và keymaps hiện tại. |
| `<leader>qq` | Thoát toàn bộ Neovim. |

> Một số tên plugin trong phần này là dependency hoặc được cấu hình thông qua plugin khác. Danh sách thực tế được xác định bởi các file trong `lua/plugins/` và `lazy-lock.json`.
