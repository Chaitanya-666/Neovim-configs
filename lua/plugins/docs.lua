-- ~/.config/nvim/lua/plugins/docs.lua
-- Typst (lab reports) and Markdown. LaTeX lives in latex.lua.

return {
  -- Live Typst preview in the browser, scrolls with the cursor. tinymist (LSP) gives completion/errors.
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    version = "1.*",
    opts = {
      dependencies_bin = { tinymist = "tinymist" }, -- reuse Mason's tinymist
    },
    keys = {
      { "<leader>lp", "<cmd>TypstPreviewToggle<cr>", desc = "Typst: Toggle live preview", ft = "typst" },
      { "<leader>ls", "<cmd>TypstPreviewSyncCursor<cr>", desc = "Typst: Sync preview to cursor", ft = "typst" },
      {
        "<leader>lc",
        function() vim.cmd("!typst compile " .. vim.fn.shellescape(vim.fn.expand("%"))) end,
        desc = "Typst: Compile to PDF",
        ft = "typst",
      },
      {
        "<leader>lw",
        function()
          Snacks.terminal("typst watch " .. vim.fn.shellescape(vim.fn.expand("%")), { win = { position = "bottom", height = 0.2 } })
        end,
        desc = "Typst: Watch (recompile on save)",
        ft = "typst",
      },
    },
  },

  -- Rendered headings, tables, code blocks and checkboxes inside Markdown buffers
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "codecompanion", "quarto" },
    opts = {
      file_types = { "markdown", "codecompanion", "quarto" },
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false },
      completions = { blink = { enabled = true } },
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle Markdown render", ft = "markdown" },
    },
  },
}
