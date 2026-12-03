-- ~/.config/nvim/lua/plugins/telescope.lua

local function safe_picker(picker_name, opts)
  return function()
    local current_win = vim.api.nvim_get_current_win()
    local current_buf = vim.api.nvim_win_get_buf(current_win)
    local ft = vim.bo[current_buf].filetype
    
    if ft == "NvimTree" or ft == "neo-tree" or vim.bo[current_buf].buftype == "nofile" then
      -- Try to find a normal window
      local wins = vim.api.nvim_tabpage_list_wins(0)
      local found = false
      for _, win in ipairs(wins) do
        local buf = vim.api.nvim_win_get_buf(win)
        local win_ft = vim.bo[buf].filetype
        local win_bt = vim.bo[buf].buftype
        if win_ft ~= "NvimTree" and win_ft ~= "neo-tree" and win_bt ~= "nofile" then
          vim.api.nvim_set_current_win(win)
          found = true
          break
        end
      end
      if not found then
        vim.cmd("wincmd w")
      end
    end
    
    local resolved_opts = opts
    if type(opts) == "function" then
      resolved_opts = opts()
    end
    require('telescope.builtin')[picker_name](resolved_opts)
  end
end

return {
  {
    'nvim-telescope/telescope.nvim',
    version = false, -- track master (0.1.x is too old for Neovim 0.12)
    cmd = 'Telescope',
    dependencies = {
      'nvim-lua/plenary.nvim',
      {
        'nvim-telescope/telescope-fzf-native.nvim',
        build = 'make', -- NOTE: This requires 'make' and 'gcc' to be installed
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },
    },
    keys = {
      { '<leader>ff', safe_picker('find_files'), desc = '[F]ind [F]iles' },
      { '<leader>gf', safe_picker('git_files'), desc = 'Search [G]it [F]iles' },
      { '<leader>fs', safe_picker('live_grep'), desc = '[F]ind by [G]rep' },
      { '<leader>fw', safe_picker('grep_string'), desc = '[F]ind current [W]ord' },
      { '<leader>fd', safe_picker('diagnostics'), desc = '[F]ind [D]iagnostics' },
      { '<leader>fr', safe_picker('resume'), desc = '[F]ind [R]esume' },
      { '<leader>fo', safe_picker('oldfiles'), desc = '[F]ind [O]ldfiles' },
      { '<leader>fb', safe_picker('buffers'), desc = '[F]ind [B]uffers' },
      { '<leader>fg', safe_picker('live_grep'), desc = '[F]ind by [G]rep' },
      { '<leader><space>', safe_picker('find_files'), desc = 'Find files' },
      { '<leader>fh', safe_picker('help_tags'), desc = '[F]ind [H]elp' },
      { '<leader>fk', safe_picker('keymaps'), desc = '[F]ind [K]eymaps' },
      { '<leader>f:', safe_picker('commands'), desc = '[F]ind commands' },
      { '<leader>fm', safe_picker('marks'), desc = '[F]ind [M]arks' },
      { '<leader>fq', safe_picker('quickfix'), desc = '[F]ind [Q]uickfix' },
      { '<leader>fz', safe_picker('colorscheme', { enable_preview = true }), desc = 'Colorschemes' },
      { '<leader>fc', safe_picker('find_files', { cwd = vim.fn.stdpath('config') }), desc = '[F]ind [C]onfig file' },
      { '<leader>gc', safe_picker('git_commits'), desc = 'Git commits' },
      { '<leader>gs', safe_picker('git_status'), desc = 'Git status' },
      { '<leader>gb', safe_picker('git_branches'), desc = 'Git branches' },
      {
        '<leader>/',
        safe_picker('current_buffer_fuzzy_find', function()
          return require('telescope.themes').get_dropdown {
            winblend = 10,
            previewer = false,
          }
        end),
        desc = '[/] Fuzzily search in current buffer',
      },
    },
    config = function()
      local telescope = require('telescope')
      local actions = require('telescope.actions')

      telescope.setup({
        defaults = {
          prompt_prefix = "    ",
          sorting_strategy = "ascending",
          layout_config = { horizontal = { prompt_position = "top", preview_width = 0.55 }, width = 0.87, height = 0.8 },
          selection_caret = " ",
          path_display = { "truncate" },
          -- Enable deep search (search hidden files and folders, but ignore .git)
          vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
            "--hidden",
            "--glob=!.git/",
          },
          mappings = {
            i = {
              ['<C-k>'] = actions.move_selection_previous,
              ['<C-j>'] = actions.move_selection_next,
              ['<C-q>'] = actions.send_selected_to_qflist + actions.open_qflist,
              ["<C-d>"] = actions.preview_scrolling_down,
              ["<C-u>"] = actions.preview_scrolling_up,
            },
          },
        },
        pickers = {
          find_files = {
            hidden = true,
            -- If you use fd or rg for find_files, it will now show hidden files
            find_command = { "rg", "--files", "--hidden", "--glob", "!.git/*" },
          },
          live_grep = {
            additional_args = function()
              return { "--hidden", "--glob=!.git/" }
            end,
          },
          grep_string = {
            additional_args = function()
              return { "--hidden", "--glob=!.git/" }
            end,
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      })

      -- Enable telescope fzf native, if installed
      pcall(telescope.load_extension, 'fzf')
      pcall(telescope.load_extension, 'ui-select')
    end,
  },
}
