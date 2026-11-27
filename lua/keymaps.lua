local M = {}
local map = vim.keymap.set
map("n", "q", "<cmd>quit<CR>", { desc = "Quit window" })

local silent = { noremap = true, silent = true }

-- Window navigation and resizing
map("n", "<C-h>", "<C-w>h", { desc = "Move to the left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to the lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to the upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to the right window" })
map("n", "<S-h>", "<cmd>vertical resize -2<CR>", silent)
map("n", "<S-j>", "<cmd>resize -2<CR>", silent)
map("n", "<S-k>", "<cmd>resize +2<CR>", silent)
map("n", "<S-l>", "<cmd>vertical resize +2<CR>", silent)
map("n", "|", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "H", "<cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "J", "<cmd>resize -2<CR>", { desc = "Decrease window height" })
map("n", "K", "<cmd>resize +2<CR>", { desc = "Increase window height" })
map("n", "L", "<cmd>vertical resize +2<CR>", { desc = "Increase window width" })
map("n", "\\", "<cmd>split<CR>", { desc = "Horizontal split" })

-- Editing and buffers
map("i", "jk", "<Esc>", silent)
map("i", "kj", "<Esc>", silent)
map("n", "u", "<cmd>undo<CR>", { desc = "Undo" })
map("n", "r", "<cmd>redo<CR>", { desc = "Redo" })
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Write buffer" })
map("n", "<leader>h", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "<leader>qq", "<cmd>qa<CR>", { desc = "Quit all Neovim" })
map("n", "<leader>rr", function()
  package.loaded["options"] = nil
  package.loaded["keymaps"] = nil
  require("options")
  require("keymaps")
  vim.notify("Neovim options and keymaps reloaded", vim.log.levels.INFO)
end, { desc = "Reload options and keymaps" })

-- Telescope
map("n", "<C-p>", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
map("n", "<leader>tg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
map("n", "<leader>tc", "<cmd>Telescope git_commits<CR>", { desc = "Git commits" })
map("n", "<leader>tb", "<cmd>Telescope git_branches<CR>", { desc = "Git branches" })
map("n", "<leader>ts", "<cmd>Telescope git_status<CR>", { desc = "Git status" })
map("n", "<leader>tf", "<cmd>Telescope git_files<CR>", { desc = "Git files" })

-- File tree
map("n", "<C-n>", "<cmd>Neotree filesystem reveal left focus<CR>", { desc = "File tree" })
map("n", "<leader>bf", "<cmd>Neotree buffers reveal float<CR>", { desc = "Buffer tree" })

-- Debugging
map("n", "<leader>dt", "<cmd>DapToggleBreakpoint<CR>", { desc = "Toggle breakpoint" })
map("n", "<leader>dc", "<cmd>DapContinue<CR>", { desc = "Continue debugging" })
map("n", "<leader>dx", "<cmd>DapTerminate<CR>", { desc = "Terminate debugging" })
map("n", "<leader>do", "<cmd>DapStepOver<CR>", { desc = "Debug step over" })

-- Diagnostics and LSP
map("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
map("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics list" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
  callback = function(event)
    vim.bo[event.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
    local opts = { buffer = event.buf, silent = true }
    map("n", "gh", function()
      local clients = vim.lsp.get_clients({ bufnr = event.buf })
      for _, client in ipairs(clients) do
        if client:supports_method("textDocument/hover", event.buf) then
          vim.lsp.buf.hover()
          return
        end
      end
      vim.notify("No LSP server supports hover for this buffer", vim.log.levels.INFO)
    end, opts)
    map("n", "gi", vim.lsp.buf.implementation, opts)
    map("n", "<leader>k", vim.lsp.buf.signature_help, opts)
    map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts)
    map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts)
    map("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts)
    map("n", "<leader>D", vim.lsp.buf.type_definition, opts)
    map("n", "<leader>rn", function()
      if vim.fn.expand("<cword>") == "" then
        vim.notify("Con tro chua dung tren symbol", vim.log.levels.INFO)
        return
      end
      vim.lsp.buf.rename()
    end, opts)
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "<leader>f", function()
      vim.lsp.buf.format({ async = true })
    end, opts)
  end,
})

-- Aerial outline
map("n", "<leader>a", "<cmd>AerialToggle!<CR>", { desc = "Toggle outline" })

-- ToggleTerm
map("n", [[<C-\>]], "<cmd>ToggleTerm direction=float<CR>", { desc = "Floating terminal" })
map("n", "<F5>", "<cmd>ToggleTerm direction=horizontal<CR>", { desc = "Horizontal terminal" })

vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("TerminalKeymaps", { clear = true }),
  pattern = "term://*",
  callback = function(event)
    local opts = { buffer = event.buf, silent = true }
    map("t", "<Esc>", [[<C-\><C-n>]], opts)
    map("t", "jk", [[<C-\><C-n>]], opts)
    map("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
    map("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
    map("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
    map("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
    map("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
  end,
})

function M.aerial_on_attach(bufnr)
  local opts = { buffer = bufnr, silent = true }
  map("n", "{", "<cmd>AerialPrev<CR>", opts)
  map("n", "}", "<cmd>AerialNext<CR>", opts)
end

return M
