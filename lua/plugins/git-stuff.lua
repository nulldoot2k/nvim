return {
  {
    "tpope/vim-fugitive",
    init = function() vim.g.fugitive_github_domains = { ["github.com-personal"] = "https://github.com" } end,
    dependencies = { "tpope/vim-rhubarb" },
    keys = {
      { "<leader>gg", "<cmd>Git<CR>", desc = "Git status view" },
      { "<leader>gs", "<cmd>Git status<CR>", desc = "Git status" },
      { "<leader>gc", "<cmd>Git commit<CR>", desc = "Git commit" },
      { "<leader>gl", "<cmd>Git log --oneline --decorate --graph --all<CR>", desc = "Git history" },
      { "<leader>gF", "<cmd>Git log --oneline --follow -- %<CR>", desc = "Current file history" },
      { "<leader>go", "<cmd>GBrowse<CR>", desc = "Open file on GitHub" },
      { "<leader>gB", "<cmd>Git blame<CR>", desc = "Blame current file" },
      { "<leader>gd", "<cmd>Gvdiffsplit<CR>", desc = "Git vertical diff" },
      { "<leader>g|", "<cmd>Gvdiffsplit<CR>", desc = "Git vertical diff" },
      { "<leader>g_", "<cmd>Gvdiffsplit<CR>", desc = "Git vertical diff" },
      { "<leader>gm", "<cmd>Git mergetool<CR>", desc = "Git mergetool" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    keys = {
      {
        "<leader>gb",
        function()
          require("gitsigns").toggle_current_line_blame()
        end,
        desc = "Toggle inline line blame",
      },
      {
        "<leader>gL",
        function()
          require("gitsigns").blame_line({ full = true })
        end,
        desc = "Blame current line",
      },
      {
        "<leader>gp",
        function()
          require("gitsigns").preview_hunk()
        end,
        desc = "Preview Git hunk",
      },
      {
        "<leader>gD",
        function()
          require("gitsigns").diffthis()
        end,
        desc = "Diff current file",
      },
      {
        "<leader>gS",
        function()
          require("gitsigns").stage_hunk()
        end,
        mode = { "n", "v" },
        desc = "Stage Git hunk",
      },
      {
        "<leader>gU",
        function()
          require("gitsigns").undo_stage_hunk()
        end,
        desc = "Unstage Git hunk",
      },
    },
    config = function()
      require("gitsigns").setup {
        signs = {
          add          = { text = "┃" },
          change       = { text = "┃" },
          delete       = { text = "_" },
          topdelete    = { text = "‾" },
          changedelete = { text = "~" },
          untracked    = { text = "┆" },
        },
        signs_staged = {
          add          = { text = "┃" },
          change       = { text = "┃" },
          delete       = { text = "_" },
          topdelete    = { text = "‾" },
          changedelete = { text = "~" },
          untracked    = { text = "┆" },
        },
        signs_staged_enable = true,
        signcolumn = true,
        numhl = false,
        linehl = false,
        word_diff = false,
        watch_gitdir = {
          follow_files = true,
        },
        auto_attach = true,
        attach_to_untracked = false,
        current_line_blame = false,
        current_line_blame_opts = {
          virt_text = true,
          virt_text_pos = "eol",
          delay = 1000,
          ignore_whitespace = false,
          virt_text_priority = 100,
          use_focus = true,
        },
        current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
        sign_priority = 6,
        update_debounce = 100,
        max_file_length = 40000,
        preview_config = {
          border = "single",
          style = "minimal",
          relative = "cursor",
          row = 0,
          col = 1,
        },
      }
    end,
  },
}

