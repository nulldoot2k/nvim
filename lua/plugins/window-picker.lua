return {
  {
    's1n7ax/nvim-window-picker',
    name = 'window-picker',
    event = 'VeryLazy',
    version = '2.*',
    config = function()
      require("window-picker").setup({
        show_prompt = false,
        filter_func = function(window_ids)
          local current = vim.api.nvim_get_current_win()
          return vim.tbl_filter(function(win)
            if win == current or not vim.api.nvim_win_is_valid(win) then return false end
            local buf = vim.api.nvim_win_get_buf(win)
            local ft = vim.bo[buf].filetype
            local bt = vim.bo[buf].buftype
            local name = vim.api.nvim_buf_get_name(buf)
            if vim.wo[win].winfixbuf then return false end
            if ft == "NvimTree" or ft == "neo-tree" or ft == "neo-tree-popup" then return false end
            if bt ~= "" or name == "" then return false end
            return true
          end, window_ids)
        end,
        filter_rules = { autoselect_one = true },
      })
    end,
  },
}
