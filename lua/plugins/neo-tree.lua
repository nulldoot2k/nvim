return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
		"s1n7ax/nvim-window-picker",
	},
	config = function()
		require("neo-tree").setup({
			filesystem = {
				window = {
					mappings = {
						["w"] = "open",
						["s"] = "open_with_window_picker",
						["<A-h>"] = "toggle_hidden",
					},
				},
			},
			buffers = {
				window = {
					mappings = { ["w"] = "open", ["s"] = "open_with_window_picker" },
				},
			},
		})
		local group = vim.api.nvim_create_augroup("NeoTreeResizeKeys", { clear = true })
		vim.api.nvim_create_autocmd({ "FileType", "BufEnter", "BufWinEnter" }, {
			group = group,
			pattern = { "neo-tree", "neo-tree-popup" },
			callback = function(args)
				vim.schedule(function()
					if not vim.api.nvim_buf_is_valid(args.buf) then return end
					vim.keymap.set("n", "H", "<cmd>vertical resize -2<CR>", { buffer = args.buf, silent = true })
					vim.keymap.set("n", "J", "<cmd>resize -2<CR>", { buffer = args.buf, silent = true })
					vim.keymap.set("n", "K", "<cmd>resize +2<CR>", { buffer = args.buf, silent = true })
					vim.keymap.set("n", "L", "<cmd>vertical resize +2<CR>", { buffer = args.buf, silent = true })
				end)
			end,
		})
	end,
}
