-- ~/.config/nvim/lua/plugins/treesitter.lua
-- nvim-treesitter `main` branch (the rewrite for Neovim 0.11+): it only installs parsers/queries.
-- Highlighting, folds and indent are switched on per buffer below with Neovim's own API.
-- Parsers are compiled with tree-sitter-cli (Mason installs it). Missing parsers install on first open.

local parsers = {
  "bash", "c", "cpp", "css", "dart", "diff", "dockerfile", "git_config", "git_rebase", "gitcommit",
  "gitignore", "html", "java", "javascript", "jsdoc", "json", "lua", "luadoc", "luap", "make",
  "markdown", "markdown_inline", "prisma", "printf", "python", "query", "regex", "ron", "rust",
  "sql", "toml", "tsx", "typescript", "typst", "vim", "vimdoc", "xml", "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup()

      -- Install the baseline set in the background (no-op once installed)
      local missing = vim.tbl_filter(function(p)
        return not vim.tbl_contains(ts.get_installed(), p)
      end, parsers)
      if #missing > 0 and vim.fn.executable("tree-sitter") == 1 then ts.install(missing) end

      local no_ts_highlight = { tex = true, latex = true } -- VimTeX highlights LaTeX better

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          local ft = ev.match
          local lang = vim.treesitter.language.get_lang(ft) or ft
          if no_ts_highlight[ft] then return end

          local function enable()
            if not pcall(vim.treesitter.start, ev.buf, lang) then return end
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end

          if vim.tbl_contains(ts.get_installed(), lang) then
            enable()
          elseif vim.tbl_contains(ts.get_available(), lang) and vim.fn.executable("tree-sitter") == 1 then
            -- auto-install a parser the first time you open that language
            ts.install(lang):await(function()
              if vim.api.nvim_buf_is_valid(ev.buf) then enable() end
            end)
          end
        end,
      })
    end,
  },

  -- Treesitter text-object queries + jumps: ]f [f functions · ]c [c classes · ]a [a arguments
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    config = function()
      require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
      local move = require("nvim-treesitter-textobjects.move")
      local jumps = { f = { "@function.outer", "function" }, c = { "@class.outer", "class" }, a = { "@parameter.inner", "argument" } }
      for key, o in pairs(jumps) do
        vim.keymap.set({ "n", "x", "o" }, "]" .. key, function() move.goto_next_start(o[1], "textobjects") end, { desc = "Next " .. o[2] })
        vim.keymap.set({ "n", "x", "o" }, "[" .. key, function() move.goto_previous_start(o[1], "textobjects") end, { desc = "Prev " .. o[2] })
      end
    end,
  },

  -- Text objects (vaf, dif, cia …): f function · c class · o block/loop/if · a argument · q quote
  -- b bracket · t tag · j notebook cell. Add n/l for next/last: "danf" = delete around next function.
  {
    "echasnovski/mini.ai",
    event = "VeryLazy",
    dependencies = { "nvim-treesitter/nvim-treesitter-textobjects" },
    opts = function()
      local ai = require("mini.ai")
      local spec = {
        n_lines = 500,
        custom_textobjects = {
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
          o = ai.gen_spec.treesitter({
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
        },
      }
      local ok, nn = pcall(require, "notebook-navigator")
      if ok then spec.custom_textobjects.j = nn.miniai_spec end
      return spec
    end,
  },

  -- Auto close / rename HTML & JSX tags
  {
    "windwp/nvim-ts-autotag",
    event = { "BufReadPre", "BufNewFile" },
    opts = { opts = { enable_close = true, enable_rename = true, enable_close_on_slash = true } },
  },

  -- Colour-matched brackets (handy for Rust generics and nested closures)
  {
    "HiPhish/rainbow-delimiters.nvim",
    event = { "BufReadPost", "BufNewFile" },
    submodules = false,
  },
}
