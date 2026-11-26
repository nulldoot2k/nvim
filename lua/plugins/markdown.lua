local function cleanup_preview(source_buf)
  local preview = package.loaded["render-markdown.core.preview"]
  local preview_buf = preview and preview.buffers and preview.buffers[source_buf]
  if not preview_buf then return end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == preview_buf then
      vim.api.nvim_win_close(win, true)
    end
  end
  if vim.api.nvim_buf_is_valid(preview_buf) then
    vim.api.nvim_buf_delete(preview_buf, { force = true })
  end
end

local function close_preview()
  local preview = package.loaded["render-markdown.core.preview"]
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local source_buf = preview and preview.get and preview.get(buf)
  vim.api.nvim_win_close(win, true)

  if source_buf and vim.api.nvim_buf_is_valid(source_buf) then
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(source_buf) then
        vim.api.nvim_buf_call(source_buf, function()
          require("render-markdown").buf_disable()
        end)
      end
    end)
  end
end

local function toggle_preview()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].buftype == "nofile" and vim.bo[buf].filetype == "markdown" then
    close_preview()
    return
  end
  local render = require("render-markdown")
  render.buf_enable()
  render.preview()
end

local function quit_source()
  local source_buf = vim.api.nvim_get_current_buf()
  cleanup_preview(source_buf)

  local has_open_file = false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if buf ~= source_buf
      and vim.bo[buf].buftype == ""
      and vim.api.nvim_buf_get_name(buf) ~= ""
      and vim.bo[buf].filetype ~= "alpha"
      and vim.bo[buf].filetype ~= "neo-tree"
    then
      has_open_file = true
      break
    end
  end
  vim.cmd(has_open_file and "quit" or "qa")
end

local function setup_keymaps()
  local group = vim.api.nvim_create_augroup("MarkdownPluginKeymaps", { clear = true })

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "markdown",
    callback = function(args)
      local opts = { buffer = args.buf, silent = true }
      if vim.bo[args.buf].buftype == "nofile" then
        vim.bo[args.buf].bufhidden = "wipe"
        vim.wo.winfixbuf = true
        vim.wo.cursorline = false
        vim.keymap.set("n", "q", close_preview, vim.tbl_extend("force", opts, {
          desc = "Close Markdown preview",
        }))
        vim.keymap.set("n", "<leader>mp", close_preview, vim.tbl_extend("force", opts, {
          desc = "Close Markdown preview",
        }))
        return
      end

      vim.keymap.set("n", "q", quit_source, vim.tbl_extend("force", opts, {
        desc = "Quit Markdown source",
      }))
      vim.keymap.set("n", "<leader>mp", toggle_preview, vim.tbl_extend("force", opts, {
        desc = "Toggle Markdown preview",
      }))
      vim.keymap.set("n", "<A-m>", "<cmd>MarkdownPreview<CR>", vim.tbl_extend("force", opts, {
        desc = "Markdown browser preview",
      }))
      vim.keymap.set("n", "<A-S-m>", "<cmd>MarkdownPreviewStop<CR>", vim.tbl_extend("force", opts, {
        desc = "Stop Markdown browser preview",
      }))
    end,
  })

  vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "WinEnter" }, {
    group = group,
    callback = function(args)
      if vim.bo[args.buf].buftype == "nofile" and vim.bo[args.buf].filetype == "markdown" then
        vim.bo[args.buf].bufhidden = "wipe"
        vim.wo.winfixbuf = true
        vim.wo.cursorline = false
        vim.keymap.set("n", "q", close_preview, {
          buffer = args.buf,
          silent = true,
          desc = "Close Markdown preview",
        })
        vim.keymap.set("n", "<leader>mp", close_preview, {
          buffer = args.buf,
          silent = true,
          desc = "Close Markdown preview",
        })
      end
    end,
  })
end

return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    lazy = false,
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      enabled = false,
      overrides = {
        preview = { enabled = true, render_modes = true },
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)
      setup_keymaps()
    end,
  },
  {
    "sammaji/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
    end,
  },
}
