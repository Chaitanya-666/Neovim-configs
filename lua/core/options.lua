-- ~/.config/nvim/lua/core/options.lua

local opt = vim.opt

-- Leader keys first, so every plugin mapping sees them
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Indentation
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.shiftround = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview of :s/// in a split

-- Appearance
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true
opt.showmode = false -- lualine shows the mode
opt.laststatus = 3 -- one global statusline
opt.pumheight = 12
opt.conceallevel = 2
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " ", fold = " ", foldopen = "", foldclose = "", foldsep = " ", diff = "╱" }
opt.smoothscroll = true

-- Clipboard
if os.getenv("TERMUX_VERSION") then
  vim.g.clipboard = {
    name = "termux-clipboard",
    copy = { ["+"] = "termux-clipboard-set", ["*"] = "termux-clipboard-set" },
    paste = { ["+"] = "termux-clipboard-get", ["*"] = "termux-clipboard-get" },
    cache_enabled = 1,
  }
else
  opt.clipboard = "unnamedplus"
end

-- Backups & undo
opt.backup = false
opt.writebackup = false
opt.swapfile = false
opt.undofile = true
opt.undolevels = 10000

-- Behaviour
opt.updatetime = 200
opt.timeoutlen = 300
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.confirm = true -- ask instead of failing on :q with unsaved changes
opt.mouse = "a"
opt.virtualedit = "block"
opt.completeopt = "menu,menuone,noselect"

-- Folding: Treesitter-aware, but everything starts open (za / zc / zR / zM)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = ""
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Diagnostics look (applies to every LSP and linter)
local sev = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = { spacing = 2, source = "if_many", prefix = "●" },
  virtual_lines = false, -- <leader>uv shows full messages under the line instead
  signs = {
    text = { [sev.ERROR] = " ", [sev.WARN] = " ", [sev.INFO] = " ", [sev.HINT] = "󰌵 " },
    numhl = { [sev.ERROR] = "DiagnosticSignError", [sev.WARN] = "DiagnosticSignWarn" },
  },
  float = { border = "rounded", source = "if_many", header = "", prefix = "" },
})

-- Mason's tools (tree-sitter CLI, LSPs, formatters) on PATH from the very start.
-- Appended, so system installs (rustup, pacman) win over Mason copies.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not vim.env.PATH:find(mason_bin, 1, true) then vim.env.PATH = vim.env.PATH .. ":" .. mason_bin end

-- Python provider for remote plugins
vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim/venv/bin/python3")

-- Disable unused legacy providers for faster startup
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
