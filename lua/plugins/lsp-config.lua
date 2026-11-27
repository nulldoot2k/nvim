return {
  {
    "williamboman/mason.nvim",
    lazy = false,
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    lazy = false,
    opts = {
      -- Do not download tools during startup. Install explicitly from :Mason.
      auto_install = false,
    },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    config = function()
      local capabilities = require('cmp_nvim_lsp').default_capabilities()

      -- Cấu hình các language server bằng vim.lsp.config
      vim.lsp.config('pyright', {
        capabilities = capabilities,
      })
      vim.lsp.config('yamlls', {
        capabilities = capabilities,
      })
      vim.lsp.config('ts_ls', {
        filetypes = { "typescript", "typescriptreact", "typescript.tsx", "javascript", "javascriptreact", "javascript.jsx" }, -- Loại bỏ "typescript-language-server"
        capabilities = capabilities,
        cmd = { "typescript-language-server", "--stdio" }, -- Sửa .cmd thành đúng tên lệnh
      })
      vim.lsp.config('html', {
        capabilities = capabilities,
      })
      vim.lsp.config('clangd', {
        capabilities = capabilities,
      })
      vim.lsp.config('bashls', {
        capabilities = capabilities,
      })
      vim.lsp.config('dockerls', {
        capabilities = capabilities,
      })
      vim.lsp.config('jsonls', {
        capabilities = capabilities,
      })
      -- Gộp yamlls thành một lần cấu hình để tránh trùng lặp
      vim.lsp.config('lua_ls', {
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = {
              globals = { 'vim' },
            },
          },
        },
      })

      -- Bật các language server
      vim.lsp.enable('pyright')
      vim.lsp.enable('yamlls')
      vim.lsp.enable('ts_ls')
      vim.lsp.enable('html')
      vim.lsp.enable('lua_ls')
      vim.lsp.enable('clangd')
      vim.lsp.enable('bashls')
      vim.lsp.enable('dockerls')
      vim.lsp.enable('jsonls')

    end,
  },
}
