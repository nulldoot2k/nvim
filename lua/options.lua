local g = vim.g
local opt = vim.opt

-- Leader keys
g.mapleader = " "
g.maplocalleader = " "

-- UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.cursorcolumn = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.laststatus = 3
opt.showmode = false
opt.showtabline = 2
opt.cmdheight = 0
opt.fillchars = { eob = " ", fold = " ", vert = " " }
opt.guicursor = {
  "n-v-c:block",
  "i-ci-ve:ver25",
  "r-cr:hor20",
  "o:hor50",
  "a:blinkwait700-blinkoff400-blinkon250",
  "sm:block-blinkwait175-blinkoff150-blinkon175",
}

-- Editing and indentation
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.autoindent = true
opt.smartindent = true
opt.breakindent = true
opt.copyindent = true
opt.preserveindent = true
opt.linebreak = true
opt.wrap = true
opt.backspace = { "indent", "eol", "nostop" }
opt.virtualedit = "block"
opt.writebackup = false

-- Search and navigation
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.timeoutlen = 500
opt.updatetime = 50

-- Splits and completion
opt.splitbelow = true
opt.splitright = true
opt.equalalways = false
opt.completeopt = { "menuone", "noselect" }
opt.pumheight = 10

-- Folds
opt.foldcolumn = "0"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Input and persistence
opt.mouse = "a"
opt.undofile = true
opt.viewoptions:remove("curdir")
opt.shortmess:append({ s = true, I = true })

-- Project/plugin globals
g.markdown_recommended_style = 0
g.ui_notifications_enabled = true
g.icons_enabled = true
g.diagnostics_mode = 3
g.autopairs_enabled = true
g.cmp_enabled = true
g.lsp_handlers_enabled = true
g.codelens_enabled = true

-- Clipboard: Windows clipboard in WSL, macOS pasteboard on macOS, xclip elsewhere.
local function is_wsl()
  return vim.loop.os_uname().release:lower():find("microsoft") ~= nil
end

if is_wsl() then
  g.clipboard = {
    name = "win32yank-wsl",
    copy = {
      ["+"] = "win32yank.exe -i --crlf",
      ["*"] = "win32yank.exe -i --crlf",
    },
    paste = {
      ["+"] = "win32yank.exe -o --lf",
      ["*"] = "win32yank.exe -o --lf",
    },
    cache_enabled = true,
  }
elseif vim.fn.has("mac") == 1 then
  g.clipboard = {
    name = "macOS-pbcopy",
    copy = {
      ["+"] = "pbcopy",
      ["*"] = "pbcopy",
    },
    paste = {
      ["+"] = "pbpaste",
      ["*"] = "pbpaste",
    },
    cache_enabled = false,
  }
else
  g.clipboard = {
    name = "xclip",
    copy = {
      ["+"] = "xclip -selection clipboard",
      ["*"] = "xclip -selection primary",
    },
    paste = {
      ["+"] = "xclip -selection clipboard -o",
      ["*"] = "xclip -selection primary -o",
    },
    cache_enabled = false,
  }
end

opt.clipboard = "unnamedplus"
