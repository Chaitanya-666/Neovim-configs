-- ~/.config/nvim/lua/plugins/theme.lua

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "macchiato", -- latte, frappe, macchiato, mocha
        transparent_background = true,
        show_end_of_buffer = false,
        term_colors = true,
        custom_highlights = function(colors)
          return {
            LineNr = { fg = colors.overlay0 },
            CursorLineNr = { fg = colors.text },
          }
        end,
        dim_inactive = {
          enabled = false,
          shade = "dark",
          percentage = 0.15,
        },
        styles = {
          comments = { "italic" },
          conditionals = { "italic" },
          loops = {},
          functions = {},
          keywords = {},
          strings = {},
          variables = {},
          numbers = {},
          booleans = {},
          properties = {},
          types = {},
          operators = {},
        },
        integrations = {
          cmp = true,
          gitsigns = true,
          nvimtree = true,
          treesitter = true,
          notify = true,
          mini = {
            enabled = true,
            indentscope_method = "symbol",
          },
          indent_blankline = {
            enabled = true,
            colored_indent_levels = false,
          },
          native_lsp = {
            enabled = true,
            virtual_text = {
              errors = { "italic" },
              hints = { "italic" },
              warnings = { "italic" },
              information = { "italic" },
            },
            underlines = {
              errors = { "underline" },
              hints = { "underline" },
              warnings = { "underline" },
              information = { "underline" },
            },
            inlay_hints = {
              background = true,
            },
          },
          telescope = {
            enabled = true,
          },
          lsp_trouble = true,
          which_key = true,
          blink_cmp = true,
          snacks = { enabled = true },
          noice = true,
          mason = true,
          flash = true,
          rainbow_delimiters = true,
          diffview = true,
          render_markdown = true,
          dap = true,
          dap_ui = true,
          aerial = true,
          grug_far = true,
        },
      })
      -- Auto-detect Celestia Shell theme, fallback to Catppuccin
      local ok_caelestia = pcall(vim.cmd.colorscheme, "caelestia")
      if not ok_caelestia then
        vim.cmd.colorscheme "catppuccin"
      end
    end,
  },
}