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
                  default = "qwen3:4b",
                },
                num_ctx = { default = 16384 },
                think = { default = false },
                keep_alive = { default = "30m" },
              },
            })
          end,
        },
      },
      interactions = {
        chat = {
          adapter = { name = "ollama", model = "qwen3:4b" },
          sessions = {
            enabled = true,
            autosave = true,
            continuous_save = true,
            save_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "codecompanion", "sessions"),
          },
        },
        inline = { adapter = { name = "ollama", model = "qwen3:4b" } },
        cmd = { adapter = { name = "ollama", model = "qwen3:4b" } },
        background = { adapter = { name = "ollama", model = "qwen3:4b" } },
      },
      display = {
        chat = {
          window = {
            buflisted = false,
            layout = "vertical",
            position = "right",
            full_height = true,
            -- Match Neo-tree's default width instead of taking roughly a third
            -- of the screen. The user can still resize it with <S-h>/<S-l>.
            width = 40,
            opts = {
              breakindent = true,
              linebreak = true,
              wrap = true,
            },
          },
          -- This message is rendered as virtual text at EOL, so Neovim cannot
          -- wrap it automatically. Split it explicitly for narrow chat panes.
          intro_message = "Welcome to CodeCompanion ✨!\nPress ? for options",
        },
      },
    },
    config = function(_, opts)
      require("codecompanion").setup(opts)
      require("ollama_lifecycle").setup()
      local function apply_chat_wrap(win)
        if not vim.api.nvim_win_is_valid(win) then return end
        local buf = vim.api.nvim_win_get_buf(win)
        local ft = vim.bo[buf].filetype
        if ft == "codecompanion" or ft == "codecompanion_chat_input" then
          vim.wo[win].wrap = true
          vim.wo[win].linebreak = true
          vim.wo[win].breakindent = true
          vim.bo[buf].textwidth = 0
          vim.bo[buf].wrapmargin = 0
        end
      end

      local function schedule_chat_wrap(win)
        vim.schedule(function()
          apply_chat_wrap(win)
        end)
      end

      vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter", "WinEnter", "WinResized" }, {
        group = vim.api.nvim_create_augroup("CodeCompanionWrap", { clear = true }),
        callback = function(args)
          local win = vim.fn.bufwinid(args.buf)
          if win ~= -1 then schedule_chat_wrap(win) end
        end,
      })
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("CodeCompanionIsolatedKeys", { clear = true }),
        pattern = { "codecompanion", "codecompanion_chat_input" },
        callback = function(args)
          vim.keymap.set("n", "q", "<Nop>", {
            buffer = args.buf,
            silent = true,
            desc = "Disabled in CodeCompanion",
          })
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeCompanionChatOpened",
        group = vim.api.nvim_create_augroup("CodeCompanionRightmost", { clear = true }),
        callback = function(args)
          local chat = require("codecompanion").buf_get_chat(args.data.bufnr)
          if chat and chat.ui.winnr and vim.api.nvim_win_is_valid(chat.ui.winnr) then
            vim.api.nvim_set_current_win(chat.ui.winnr)
            -- The chat is isolated by its own window/layout and by Neo-tree's
            -- `open_in_code` command. Do not use winfixbuf here: Bufferline
            -- and normal buffer navigation may legitimately run while focus
            -- is in the chat window.
            vim.wo[chat.ui.winnr].winfixbuf = false
            apply_chat_wrap(chat.ui.winnr)
            _G.CodeCompanionClose = function()
              local current = require("codecompanion.interactions.chat").last_chat()
              if current and current.ui:is_visible() then current.ui:hide() end
            end
            vim.wo[chat.ui.winnr].winbar = "%#CodeCompanionChatHeader# CodeCompanion %=%@v:lua.CodeCompanionMaximize@[ ]%T  %@v:lua.CodeCompanionClose@[x]%T "
            vim.cmd("wincmd L")
            -- CodeCompanion can retain a previous split size. Re-apply the
            -- compact right rail every time the chat is shown.
            vim.api.nvim_win_set_width(chat.ui.winnr, math.min(40, math.max(20, vim.o.columns - 1)))
          end
        end,
      })
      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeCompanionChatCreated",
        group = vim.api.nvim_create_augroup("CodeCompanionStatus", { clear = true }),
        callback = function(args)
          local chat = require("codecompanion").buf_get_chat(args.data.bufnr)
          if not chat then return end
          local saved_chat_layout = nil
          local function stop_request()
            if chat.current_request or chat.tool_orchestrator then
              chat:stop()
              vim.notify("Ollama: cancelled", vim.log.levels.WARN, { title = "CodeCompanion" })
            else
              vim.cmd("CodeCompanionChat Toggle")
            end
          end
          -- Chat is an isolated panel: q must never quit Neovim or close the
          -- chat. Use Space-a-i or the [x] winbar button to hide it.
          vim.keymap.set("n", "q", "<Nop>", { buffer = args.data.bufnr, silent = true, desc = "Disabled in chat" })
          local function toggle_chat_size()
            local w = chat.ui.winnr
            if not vim.api.nvim_win_is_valid(w) then return end
            if saved_chat_layout then
              vim.cmd(saved_chat_layout.cmd)
              for _, item in ipairs(saved_chat_layout.windows) do
                if vim.api.nvim_win_is_valid(item.win) then
                  pcall(vim.api.nvim_win_set_width, item.win, item.width)
                  pcall(vim.api.nvim_win_set_height, item.win, item.height)
                end
              end
              saved_chat_layout = nil
            else
              vim.api.nvim_set_current_win(w)
              local windows = {}
              for _, win in ipairs(vim.api.nvim_list_wins()) do
                windows[#windows + 1] = { win = win, width = vim.api.nvim_win_get_width(win), height = vim.api.nvim_win_get_height(win) }
              end
              saved_chat_layout = { cmd = vim.fn.winrestcmd(), windows = windows }
              vim.cmd("wincmd |")
              vim.cmd("wincmd _")
            end
          end
          vim.keymap.set("n", "<leader>am", toggle_chat_size, { buffer = args.data.bufnr, silent = true, desc = "Maximize chat" })
          _G.CodeCompanionMaximize = toggle_chat_size
          vim.keymap.set("i", "<C-c>", function() vim.cmd("stopinsert"); stop_request() end, { buffer = args.data.bufnr, silent = true, desc = "Stop Ollama request" })
          chat:add_callback("on_submitted", function()
            vim.notify("Ollama: processing...", vim.log.levels.INFO, { title = "CodeCompanion" })
          end)
          chat:add_callback("on_completed", function(_, data)
            if data and data.status == "error" then
              vim.notify("Ollama: error", vim.log.levels.ERROR, { title = "CodeCompanion" })
            else
              vim.notify("Ollama: done", vim.log.levels.INFO, { title = "CodeCompanion" })
            end
          end)
          chat:add_callback("on_cancelled", function()
            vim.notify("Ollama: cancelled", vim.log.levels.WARN, { title = "CodeCompanion" })
          end)
        end,
      })
    end,
    keys = {
      { "<leader>ai", function() if require("ollama_lifecycle").ensure() then vim.cmd("CodeCompanionChat Toggle") end end, mode = "n", desc = "AI chat" },
      { "<leader>ar", function() if require("ollama_lifecycle").ensure() then require("codecompanion").sessions() end end, mode = "n", desc = "AI resume session" },
      { "<leader>as", function() require("ollama_monitor").toggle() end, mode = "n", desc = "Ollama status" },
      { "<leader>ac", function() if require("ollama_lifecycle").ensure() then vim.cmd("CodeCompanionChat") end end, mode = { "n", "v" }, desc = "AI chat new" },
      { "<leader>ae", function() if require("ollama_lifecycle").ensure() then vim.cmd("CodeCompanion") end end, mode = { "n", "v" }, desc = "AI inline edit" },
      { "<leader>aa", function() if require("ollama_lifecycle").ensure() then vim.cmd("CodeCompanionActions") end end, mode = { "n", "v" }, desc = "AI actions" },
    },
  },
}
