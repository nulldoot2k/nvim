return {
  {
    "catppuccin/nvim",
    lazy = false,
    name = "catppuccin",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme "catppuccin"

      local themes = {
        { label = "Catppuccin Mocha", plugin = "catppuccin", scheme = "catppuccin-mocha" },
        { label = "Catppuccin Macchiato", plugin = "catppuccin", scheme = "catppuccin-macchiato" },
        { label = "Catppuccin Frappe", plugin = "catppuccin", scheme = "catppuccin-frappe" },
        { label = "Catppuccin Latte (light)", plugin = "catppuccin", scheme = "catppuccin-latte" },
        { label = "TokyoNight Night", plugin = "tokyonight.nvim", scheme = "tokyonight-night" },
        { label = "TokyoNight Storm", plugin = "tokyonight.nvim", scheme = "tokyonight-storm" },
        { label = "TokyoNight Day (light)", plugin = "tokyonight.nvim", scheme = "tokyonight-day" },
        { label = "Kanagawa Wave", plugin = "kanagawa.nvim", scheme = "kanagawa-wave" },
        { label = "Kanagawa Dragon", plugin = "kanagawa.nvim", scheme = "kanagawa-dragon" },
        { label = "Kanagawa Lotus (light)", plugin = "kanagawa.nvim", scheme = "kanagawa-lotus" },
        { label = "Rose Pine", plugin = "rose-pine", scheme = "rose-pine" },
        { label = "Rose Pine Dawn (light)", plugin = "rose-pine", scheme = "rose-pine-dawn" },
        { label = "Nightfox", plugin = "nightfox.nvim", scheme = "nightfox" },
        { label = "Carbonfox", plugin = "nightfox.nvim", scheme = "carbonfox" },
        { label = "Dawnfox (light)", plugin = "nightfox.nvim", scheme = "dawnfox" },
        { label = "Dracula", plugin = "dracula.nvim", scheme = "dracula" },
        { label = "Neovim Default", scheme = "default" },
        { label = "Habamax", scheme = "habamax" },
        { label = "Lunaperche", scheme = "lunaperche" },
        { label = "Slate", scheme = "slate" },
      }

      vim.keymap.set("n", "<leader>c", function()
        vim.ui.select(themes, {
          prompt = "Chon giao dien / background",
          format_item = function(item) return item.label end,
        }, function(choice)
          if choice then
            if choice.plugin then
              require("lazy").load({ plugins = { choice.plugin } })
            end
            vim.schedule(function()
              vim.cmd.colorscheme(choice.scheme)
            end)
          end
        end)
      end, { desc = "Choose colorscheme" })
    end
  }
}
