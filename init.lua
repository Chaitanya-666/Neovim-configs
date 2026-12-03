-- ~/.config/nvim/init.lua
-- Needs Neovim 0.11+ (built for 0.12). The old 0.10 build used to live in
-- ~/.local/bin/nvim and forced polyfills + version pins; it is retired now.

if vim.fn.has("nvim-0.11") == 0 then
  vim.api.nvim_echo({ { "This config needs Neovim 0.11+. Run `which nvim` and check you're not on an old build.", "ErrorMsg" } }, true, {})
  return
end

-- Core (leader key is set in options, before any plugin loads)
require("core.options")
require("core.keymaps")
require("core.autocmds")
require("core.commands")
require("core.performance")

-- Bootstrap lazy.nvim  (`:help lazy.nvim.txt`)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  ui = { border = "rounded", backdrop = 100 },
  install = { colorscheme = { "caelestia", "catppuccin" } },
  change_detection = { notify = false },
  checker = { enabled = true, notify = false },
  rocks = { enabled = false },
  performance = {
    rtp = {
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin", "netrwPlugin" },
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
