-- ~/.config/nvim/lua/plugins/ui.lua

return {
  -- snacks.nvim: many small QoL modules from one plugin
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true }, -- huge files open fast (no LSP/treesitter)
      quickfile = { enabled = true },
      indent = { enabled = true, animate = { duration = { step = 15, total = 250 } } }, -- indent guides + current scope
      scope = { enabled = true },
      scroll = { enabled = true, animate = { duration = { step = 10, total = 150 } } },
      words = { enabled = true }, -- highlight other uses of the symbol under cursor; ]] / [[ jump
      input = { enabled = true }, -- nice vim.ui.input popups (rename etc.)
      statuscolumn = { enabled = true, folds = { open = true, git_hl = true } },
      terminal = { win = { border = "rounded" } },
      lazygit = { configure = true },
      zen = { toggles = { dim = true, git_signs = false, diagnostics = false } },
      styles = { input = { relative = "cursor", row = -3, col = 0 } },
    },
    keys = {
      { "<C-/>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "Toggle terminal" },
      { "<C-_>", function() Snacks.terminal() end, mode = { "n", "t" }, desc = "which_key_ignore" },
      { "<leader>tt", function() Snacks.terminal() end, desc = "Terminal (bottom)" },
      { "<leader>tf", function() Snacks.terminal(nil, { win = { position = "float" } }) end, desc = "Terminal (float)" },
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer" },
      { "<leader>bo", function() Snacks.bufdelete.other() end, desc = "Delete other buffers" },
      { "<leader>gg", function() Snacks.lazygit() end, desc = "LazyGit" },
      { "<leader>gl", function() Snacks.lazygit.log() end, desc = "LazyGit log" },
      { "<leader>gB", function() Snacks.gitbrowse() end, mode = { "n", "x" }, desc = "Open on GitHub" },
      { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
      { "<leader>.", function() Snacks.scratch() end, desc = "Scratch buffer" },
      { "]]", function() Snacks.words.jump(vim.v.count1) end, mode = { "n", "t" }, desc = "Next reference" },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, mode = { "n", "t" }, desc = "Prev reference" },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          -- <leader>u = UI toggles; which-key shows the current on/off state
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("relativenumber", { name = "Relative numbers" }):map("<leader>uL")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.option("conceallevel", { off = 0, on = 2, name = "Conceal" }):map("<leader>uc")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.scroll():map("<leader>uS")
          Snacks.toggle.dim():map("<leader>uD")
          Snacks.toggle.zen():map("<leader>uz")
          Snacks.toggle.new({
            id = "virtual_lines",
            name = "Diagnostics under lines",
            get = function() return vim.diagnostic.config().virtual_lines ~= false end,
            set = function(on)
              vim.diagnostic.config({ virtual_lines = on and { current_line = true } or false, virtual_text = not on and { spacing = 2, source = "if_many", prefix = "●" } or false })
            end,
          }):map("<leader>uv")
          Snacks.toggle.new({
            id = "autoformat",
            name = "Format on save",
            get = function() return not vim.g.disable_autoformat end,
            set = function(on) vim.g.disable_autoformat = not on end,
          }):map("<leader>uf")
          Snacks.toggle.new({
            id = "git_blame",
            name = "Git line blame",
            get = function() return require("gitsigns.config").config.current_line_blame end,
            set = function(on) require("gitsigns").toggle_current_line_blame(on) end,
          }):map("<leader>ub")
        end,
      })
    end,
  },

  -- Buffer tabs
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = "nvim-tree/nvim-web-devicons",
    keys = {
      { "<Tab>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
      { "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", desc = "Prev buffer" },
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Pin buffer" },
      { "<leader>bP", "<cmd>BufferLineGroupClose ungrouped<cr>", desc = "Delete unpinned buffers" },
      { "<leader>bl", "<cmd>BufferLineCloseLeft<cr>", desc = "Delete buffers to the left" },
      { "<leader>br", "<cmd>BufferLineCloseRight<cr>", desc = "Delete buffers to the right" },
      { "<leader>bj", "<cmd>BufferLinePick<cr>", desc = "Pick buffer" },
    },
    opts = {
      options = {
        mode = "buffers",
        separator_style = "slant",
        close_command = function(n) Snacks.bufdelete(n) end,
        right_mouse_command = function(n) Snacks.bufdelete(n) end,
        diagnostics = "nvim_lsp",
        diagnostics_indicator = function(count, level)
          local icon = level:match("error") and " " or " "
          return " " .. icon .. count
        end,
        offsets = {
          { filetype = "NvimTree", text = "  Explorer", text_align = "left", separator = true },
          { filetype = "aerial", text = "  Outline", text_align = "left", separator = true },
        },
        show_buffer_close_icons = true,
        show_close_icon = false,
        color_icons = true,
        modified_icon = "●",
        always_show_bufferline = false,
      },
    },
  },

  -- Keymap popup: press <Space> (or g, z, ], [ …) and wait
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "helix",
      delay = 250,
      spec = {
        { "<leader>a", group = "AI", icon = "󱙺 " },
        { "<leader>b", group = "Buffers" },
        { "<leader>c", group = "Code" },
        { "<leader>d", group = "Debug" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>h", group = "Git hunks" },
        { "<leader>j", group = "Jupyter / notebook", icon = "󰠮 " },
        { "<leader>l", group = "Language (Rust · Cargo · Typst · TeX)", icon = " " },
        { "<leader>q", group = "Session / quit" },
        { "<leader>s", group = "Search & replace" },
        { "<leader>t", group = "Terminal" },
        { "<leader>u", group = "UI toggles" },
        { "<leader>w", group = "Windows" },
        { "<leader>x", group = "Diagnostics / lists" },
        { "gr", group = "LSP (built-in)" },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
        { "z", group = "fold / view" },
      },
    },
    keys = {
      { "<leader>k", function() require("which-key").show({ global = false }) end, desc = "Keymaps for this buffer" },
    },
  },

  -- Cmdline popup, message history, LSP progress
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    opts = {
      lsp = {
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        progress = { enabled = true, view = "mini" },
        signature = { enabled = false }, -- blink.cmp shows signatures
      },
      routes = {
        { filter = { event = "msg_show", any = { { find = "%d+L, %d+B" }, { find = "; after #%d+" }, { find = "; before #%d+" } } }, view = "mini" },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = true,
        lsp_doc_border = true,
      },
    },
    keys = {
      { "<leader>xn", "<cmd>Noice history<cr>", desc = "Message history" },
      { "<leader>xN", "<cmd>Noice dismiss<cr>", desc = "Dismiss notifications" },
    },
  },

  {
    "rcarriga/nvim-notify",
    lazy = true,
    opts = { timeout = 3000, render = "wrapped-compact", stages = "fade", top_down = false, background_colour = "#000000" },
  },

  -- Show #hex / rgb() / tailwind colours inline
  {
    "brenoprata10/nvim-highlight-colors",
    event = { "BufReadPost", "BufNewFile" },
    opts = { render = "virtual", virtual_symbol = "■", enable_tailwind = true },
  },
}
