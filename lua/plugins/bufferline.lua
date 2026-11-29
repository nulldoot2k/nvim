return {
  'akinsho/bufferline.nvim',
  version = "*",
  dependencies = 'nvim-tree/nvim-web-devicons',
  config = function()
    local bufferline = require("bufferline")
    local active_editor_buf
    local editor_history = {}
    local excluded_filetypes = {
      ["neo-tree"] = true,
      ["neo-tree-popup"] = true,
      codecompanion = true,
      codecompanion_chat_input = true,
    }
    local function is_editor_buffer(bufnr)
      return bufnr
        and vim.api.nvim_buf_is_valid(bufnr)
        and vim.bo[bufnr].buftype == ""
        and vim.api.nvim_buf_get_name(bufnr) ~= ""
        and not excluded_filetypes[vim.bo[bufnr].filetype]
    end
    vim.api.nvim_create_autocmd("BufEnter", {
      group = vim.api.nvim_create_augroup("BufferlinePreviousEditor", { clear = true }),
      callback = function(args)
        if is_editor_buffer(args.buf) and args.buf ~= active_editor_buf then
          active_editor_buf = args.buf
          table.insert(editor_history, args.buf)
          if #editor_history > 100 then table.remove(editor_history, 1) end
        end
      end,
    })
    local function close_buffer(bufnr)
      local target_win = require("window_target").focus()
      if not target_win then return end

      local is_current = vim.api.nvim_win_get_buf(target_win) == bufnr
      local next_buf
      if is_current then
        for index = #editor_history, 1, -1 do
          local candidate = editor_history[index]
          if candidate ~= bufnr and is_editor_buffer(candidate) then
            next_buf = candidate
            break
          end
        end
      else
        next_buf = vim.api.nvim_win_get_buf(target_win)
      end
      if next_buf == bufnr or not is_editor_buffer(next_buf) then next_buf = nil end
      if not next_buf then
        for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
          if info.bufnr ~= bufnr and is_editor_buffer(info.bufnr) then
            next_buf = info.bufnr
            break
          end
        end
      end

      if vim.api.nvim_win_is_valid(target_win) then
        vim.api.nvim_set_current_win(target_win)
        if next_buf and vim.api.nvim_buf_is_valid(next_buf) then
          -- Switch first so deleting the current buffer never removes the
          -- editor window and leaves Neo-tree occupying the whole tabpage.
          vim.api.nvim_set_current_buf(next_buf)
        end
      end
      vim.api.nvim_buf_delete(bufnr, { force = true })
      if next_buf and vim.api.nvim_buf_is_valid(next_buf) then
        local destination = vim.api.nvim_win_is_valid(target_win)
          and target_win
          or require("window_target").find()
        if destination and vim.api.nvim_win_is_valid(destination) then
          vim.api.nvim_set_current_win(destination)
          vim.api.nvim_set_current_buf(next_buf)
        end
      end
    end
    bufferline.setup({
      options = {
        mode = 'buffers',
        indicator_icon = "▎",
        modified_icon = "●",
        buffer_close_icon = "x",
        close_icon = "x",
        close_command = close_buffer,
        left_trunc_marker = "",
        right_trunc_marker = "",
        numbers = "ordinal",
        max_name_length = 15,
        max_prefix_length = 6,
        diagnostics = "nvim_lsp",
        show_buffer_icons = true,
        show_buffer_close_icons = true,
        show_close_icon = false,
        -- Bufferline clicks must target an editor window, never CodeCompanion.
        left_mouse_command = function(bufnr)
          require("window_target").edit_buffer(bufnr)
        end,
        persist_buffer_sort = true,
        enforce_regular_tabs = true,
        diagnostics_indicator = function(count, level)
          local icon = level:match("error") and "" or ""
          return icon .. count
        end,
        offsets = {
          {
            filetype = "NvimTree",
            text = "File Explorer",
            highlight = "Directory",
            separator = true,
          }
        },
      },
    })
  end
}
