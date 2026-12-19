-- ~/.config/nvim/lua/plugins/lsp.lua
-- Native LSP (Neovim 0.11+): vim.lsp.config() sets options, vim.lsp.enable() turns a server on.
-- nvim-lspconfig only ships the default server configs (cmd, filetypes, root markers).
-- Mason installs the servers; mason-lspconfig enables whatever Mason has installed.
-- Rust is NOT here: rustaceanvim (plugins/rust.lua) owns rust-analyzer.

-- Language servers Mason keeps installed (names are nvim-lspconfig names)
local servers = {
  -- Python
  "pyright", "ruff",
  -- Web / full stack
  "ts_ls", "eslint", "html", "cssls", "tailwindcss", "emmet_ls", "prismals",
  -- C / C++
  "clangd",
  -- Data / config files
  "jsonls", "yamlls", "taplo",
  -- Docs
  "tinymist", "marksman", "texlab",
  -- Shell / Lua
  "bashls", "lua_ls",
}

-- Non-LSP tools Mason keeps installed (formatters, debuggers, CLIs)
local tools = {
  "stylua", "prettierd", "prettier", "shfmt", "shellcheck", "clang-format",
  "codelldb", "debugpy", -- debuggers (Rust/C/C++, Python)
  "rust-analyzer", -- fallback; a rustup/pacman rust-analyzer on PATH wins (mason PATH = append)
  "tree-sitter-cli", -- nvim-treesitter compiles parsers with it
}

return {
  { "b0o/SchemaStore.nvim", lazy = true, version = false },

  -- Lua LSP that understands Neovim's API and your plugins (for editing this config)
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },

  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    build = ":MasonUpdate",
    opts = {
      PATH = "append", -- system binaries (rustup, pacman) take priority over Mason's copies
      ui = {
        border = "rounded",
        icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" },
      },
    },
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    event = "VeryLazy",
    opts = { ensure_installed = tools, run_on_start = true, start_delay = 3000 },
  },

  -- Live preview while renaming a symbol (<leader>cr)
  { "smjonas/inc-rename.nvim", cmd = "IncRename", opts = {} },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
      "b0o/SchemaStore.nvim",
    },
    config = function()
      -- Every server gets blink.cmp's completion capabilities
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

      -- Per-server settings ---------------------------------------------------
      vim.lsp.config("jsonls", {
        settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
      })

      vim.lsp.config("yamlls", {
        settings = {
          yaml = {
            schemaStore = { enable = false, url = "" }, -- SchemaStore.nvim provides them
            schemas = require("schemastore").yaml.schemas(),
            validate = true,
            format = { enable = true },
          },
        },
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            completion = { callSnippet = "Replace" },
            hint = { enable = true, arrayIndex = "Disable" },
            workspace = { checkThirdParty = false },
          },
        },
      })

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu", "--completion-style=detailed", "--function-arg-placeholders=1" },
      })

      -- Pyright does types; Ruff does lint, imports and formatting
      vim.lsp.config("pyright", {
        settings = {
          pyright = { disableOrganizeImports = true },
          python = { analysis = { typeCheckingMode = "basic", autoImportCompletions = true } },
        },
      })

      vim.lsp.config("tinymist", {
        settings = { formatterMode = "typstyle", exportPdf = "never", semanticTokens = "disable" },
      })

      vim.lsp.config("texlab", {
        settings = {
          texlab = {
            build = { executable = "latexmk", args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" }, onSave = false },
            chktex = { onOpenAndSave = true, onEdit = false },
            diagnostics = { ignoredPatterns = { "Overfull", "Underfull", "specifier changed to" } },
            formatterLineLength = 80,
          },
        },
      })

      -- Install + auto-enable Mason servers (rust_analyzer is left to rustaceanvim)
      require("mason-lspconfig").setup({
        ensure_installed = servers,
        automatic_enable = { exclude = { "rust_analyzer" } },
      })

      -- Snacks.words asks for documentHighlight on every cursor stop. A server error there
      -- (tsserver's "No Project" while it reloads a project) only means "no highlight this
      -- time", but Neovim's default handler shows it as a full-screen stack-trace popup.
      -- Drop errors for this method only; other request errors still surface.
      vim.lsp.handlers["textDocument/documentHighlight"] = function(err, result, ctx)
        if err or not result then return end
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if client and ctx.bufnr and vim.api.nvim_buf_is_valid(ctx.bufnr) then
          vim.lsp.util.buf_highlight_references(ctx.bufnr, result, client.offset_encoding)
        end
      end

      -- Servers that come from elsewhere (Flutter SDK)
      if vim.fn.executable("dart") == 1 then vim.lsp.enable("dartls") end

      -- Keymaps + per-buffer setup when any server attaches --------------------
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client then return end
          local buf = ev.buf
          local function map(keys, fn, desc, mode, extra)
            vim.keymap.set(mode or "n", keys, fn, vim.tbl_extend("force", { buffer = buf, desc = desc }, extra or {}))
          end
          local function pick(name) return function() require("telescope.builtin")[name]() end end

          -- Built in since 0.11: K hover · grn rename · gra action · grr refs · gri impl · grt type · gO symbols · <C-s> signature (insert)
          map("gd", pick("lsp_definitions"), "Goto definition")
          map("gD", vim.lsp.buf.declaration, "Goto declaration")
          map("gI", pick("lsp_implementations"), "Goto implementation")
          map("gy", pick("lsp_type_definitions"), "Goto type definition")
          map("gR", pick("lsp_references"), "References (picker)")
          map("gK", vim.lsp.buf.signature_help, "Signature help")

          map("<leader>cr", function() return ":IncRename " .. vim.fn.expand("<cword>") end, "Rename symbol", "n", { expr = true })
          map("<leader>cR", function() Snacks.rename.rename_file() end, "Rename file (updates imports)")
          map("<leader>cA", function()
            vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
          end, "Source action")
          map("<leader>cc", vim.lsp.codelens.run, "Run codelens", { "n", "x" })
          map("<leader>ci", "<cmd>checkhealth vim.lsp<cr>", "LSP info")
          map("<leader>fy", pick("lsp_document_symbols"), "Symbols (file)")
          map("<leader>fY", pick("lsp_dynamic_workspace_symbols"), "Symbols (workspace)")
          if client.name ~= "rust-analyzer" then -- Rust gets grouped actions from rustaceanvim
            map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "x" })
          end

          -- Inlay hints on by default (great for learning types); <leader>uh toggles
          if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = buf })
          end

          -- Let Pyright own hover; Ruff's hover is empty
          if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
        end,
      })
    end,
  },
}
