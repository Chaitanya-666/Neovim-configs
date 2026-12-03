-- ~/.config/nvim/lua/plugins/notebooks.lua
-- .ipynb opens as a py:percent script (jupytext), cells are "# %%" blocks, code runs in an IPython REPL (iron).
-- <leader>j = Jupyter. ]j / [j jump cells, "aj"/"ij" select a cell (mini.ai).

return {
  {
    "GCBallesteros/NotebookNavigator.nvim",
    keys = {
      { "]j", function() require("notebook-navigator").move_cell("d") end, desc = "Next cell" },
      { "[j", function() require("notebook-navigator").move_cell("u") end, desc = "Prev cell" },
      { "<leader>jx", function() require("notebook-navigator").run_cell() end, desc = "Run cell" },
      { "<leader>jj", function() require("notebook-navigator").run_and_move() end, desc = "Run cell + next" },
      { "<leader>ja", function() require("notebook-navigator").run_all_cells() end, desc = "Run all cells" },
      { "<leader>jb", function() require("notebook-navigator").add_cell_below() end, desc = "Add cell below" },
      { "<leader>jB", function() require("notebook-navigator").add_cell_above() end, desc = "Add cell above" },
      { "<leader>jr", "<cmd>IronRepl<cr>", desc = "Toggle IPython REPL" },
      { "<leader>jR", "<cmd>IronRestart<cr>", desc = "Restart REPL" },
    },
    dependencies = {
      {
        "Vigemus/iron.nvim",
        cmd = { "IronRepl", "IronRestart", "IronFocus" },
        config = function()
          require("iron.core").setup({
            config = {
              scratch_repl = true,
              repl_definition = {
                python = {
                  command = { "ipython", "--no-autoindent" },
                  format = require("iron.fts.common").bracketed_paste,
                },
              },
              repl_open_cmd = require("iron.view").split.vertical.botright(50),
            },
          })
        end,
      },
    },
    config = function()
      require("notebook-navigator").setup({ repl_provider = "iron", syntax_highlight = true, activate_hydra_keys = nil })
    end,
  },

  -- Jupytext: ipynb <-> py:percent on read/write (LSP works like on a normal .py file)
  {
    "goerz/jupytext.vim",
    lazy = false,
    init = function()
      vim.g.jupytext_fmt = "py:percent"
      vim.g.jupytext_command = vim.fn.expand("~/.local/bin/jupytext-wrapper")
    end,
  },

  -- Quarto (.qmd)
  {
    "quarto-dev/quarto-nvim",
    dependencies = { "jmbuhr/otter.nvim" },
    ft = { "quarto" },
    opts = {},
  },
}
