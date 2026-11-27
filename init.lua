
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- NVM lazy-loads node/npm as shell functions. Expose the real binaries to
-- Neovim processes so Mason and formatter installers can spawn npm.
local node_bins = vim.fn.globpath(vim.fn.expand("~/.nvm/versions/node"), "*/bin", 0, 1)
if #node_bins > 0 then
  table.sort(node_bins)
  vim.env.PATH = node_bins[#node_bins] .. ":" .. vim.env.PATH
end

require("options")
require("keymaps")
require("lazy").setup("plugins", {
  rocks = {
    enabled = false,
  },
})
