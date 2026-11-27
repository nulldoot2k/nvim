return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({})

      vim.api.nvim_create_autocmd("FileType", {
        pattern = {
          "bash", "c", "cpp", "css", "dockerfile", "html", "javascript",
          "javascriptreact", "json", "jsonc", "lua", "markdown", "python",
          "query", "sh", "vim", "yaml",
        },
        callback = function(event)
          pcall(vim.treesitter.start, event.buf)
        end,
      })
    end
  }
}
