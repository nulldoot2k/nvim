local ensure_installed = {
  "stylua",
  "black",
  "isort",
  "clang-format",
  "prettier",
  "yamlfmt",
  "shfmt",
}

return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = ensure_installed,
      run_on_start = true,
    },
  },
}

