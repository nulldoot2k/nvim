return {
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = function()
      local formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        markdown = { "prettier" },
        yaml = { "yamlfmt" },
        yml = { "yamlfmt" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        c = { "clang-format" },
        cpp = { "clang-format" },
      }

      return {
        formatters_by_ft = formatters_by_ft,
        default_format_opts = {
          timeout_ms = 2000,
          async = true,
          quiet = false,
          lsp_format = "fallback",
        },
        notify_on_error = true,
        notify_no_formatters = false,
      }
    end,
  },
}

