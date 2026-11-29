return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    opts = {
      adapters = {
        http = {
          ollama = function()
            return require("codecompanion.adapters").extend("ollama", {
              schema = {
                model = {
                  default = "qwen3:8b",
                },
              },
            })
          end,
        },
      },
      interactions = {
        chat = { adapter = { name = "ollama", model = "qwen3:8b" } },
        inline = { adapter = { name = "ollama", model = "qwen3:8b" } },
        cmd = { adapter = { name = "ollama", model = "qwen3:8b" } },
        background = { adapter = { name = "ollama", model = "qwen3:8b" } },
      },
      display = {
        chat = {
          window = {
            layout = "vertical",
            width = 0.45,
          },
        },
      },
    },
    keys = {
      { "<leader>ai", "<cmd>CodeCompanionChat Toggle<CR>", mode = "n", desc = "AI chat" },
      { "<leader>ac", "<cmd>CodeCompanionChat<CR>", mode = { "n", "v" }, desc = "AI chat new" },
      { "<leader>ae", "<cmd>CodeCompanion<CR>", mode = { "n", "v" }, desc = "AI inline edit" },
      { "<leader>aa", "<cmd>CodeCompanionActions<CR>", mode = { "n", "v" }, desc = "AI actions" },
    },
  },
}
