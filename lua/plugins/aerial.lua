return {
  'stevearc/aerial.nvim',
  -- Neovim 0.11 compatibility; master now requires Neovim 0.12.
  branch = "nvim-0.11",
  opts = {},
  -- Optional dependencies
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons"
  },
  config = function()
    require("aerial").setup({
      on_attach = require("keymaps").aerial_on_attach,
    })
  end
}
