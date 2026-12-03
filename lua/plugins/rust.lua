-- ~/.config/nvim/lua/plugins/rust.lua
-- Rust: rustaceanvim runs rust-analyzer (completion, inlay types, clippy on save, run/test/debug,
-- macro expansion, docs.rs). crates.nvim manages Cargo.toml dependencies.
-- All Rust-only commands live under <leader>l ("language") in .rs / Cargo.toml buffers.

return {
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false, -- the plugin is already lazy per filetype
    init = function()
      vim.g.rustaceanvim = {
        tools = {
          float_win_config = { border = "rounded" },
          test_executor = "background", -- test results show as diagnostics
        },
        server = {
          on_attach = function(_, bufnr)
            local function map(keys, cmd, desc, mode)
              vim.keymap.set(mode or "n", keys, cmd, { buffer = bufnr, desc = "Rust: " .. desc })
            end
            map("<leader>ca", function() vim.cmd.RustLsp("codeAction") end, "Code action", { "n", "x" })
            map("K", function() vim.cmd.RustLsp({ "hover", "actions" }) end, "Hover (with actions)")
            map("<leader>lr", function() vim.cmd.RustLsp("runnables") end, "Runnables (cargo run …)")
            map("<leader>lR", function() vim.cmd.RustLsp({ "runnables", bang = true }) end, "Re-run last runnable")
            map("<leader>lt", function() vim.cmd.RustLsp("testables") end, "Tests")
            map("<leader>lT", function() vim.cmd.RustLsp({ "testables", bang = true }) end, "Re-run last test")
            map("<leader>ld", function() vim.cmd.RustLsp("debuggables") end, "Debug (codelldb)")
            map("<leader>le", function() vim.cmd.RustLsp("explainError") end, "Explain error (rustc --explain)")
            map("<leader>lD", function() vim.cmd.RustLsp("renderDiagnostic") end, "Show full compiler diagnostic")
            map("<leader>lx", function() vim.cmd.RustLsp("relatedDiagnostics") end, "Related diagnostics")
            map("<leader>lm", function() vim.cmd.RustLsp("expandMacro") end, "Expand macro")
            map("<leader>lo", function() vim.cmd.RustLsp("openDocs") end, "Open docs.rs for symbol")
            map("<leader>lc", function() vim.cmd.RustLsp("openCargo") end, "Open Cargo.toml")
            map("<leader>lp", function() vim.cmd.RustLsp("parentModule") end, "Parent module")
            map("<leader>lj", function() vim.cmd.RustLsp("joinLines") end, "Join lines")
            map("<leader>lk", function() vim.cmd.RustLsp({ "moveItem", "up" }) end, "Move item up")
            map("<leader>lJ", function() vim.cmd.RustLsp({ "moveItem", "down" }) end, "Move item down")
            map("<leader>lg", function() vim.cmd.RustLsp({ "crateGraph", "[backend]", "[output]" }) end, "Crate graph")
            map("<leader>lS", function() vim.cmd.RustLsp("syntaxTree") end, "Syntax tree")
            map("<leader>lf", function() vim.cmd.RustLsp("flyCheck") end, "Run clippy now")
          end,
          default_settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true, loadOutDirsFromCheck = true, buildScripts = { enable = true } },
              check = { command = "clippy" }, -- clippy lints teach idiomatic Rust
              procMacro = { enable = true },
              inlayHints = {
                lifetimeElisionHints = { enable = "skip_trivial" }, -- see the lifetimes the compiler infers
                closureReturnTypeHints = { enable = "with_block" },
              },
              files = { excludeDirs = { ".git", "target", "node_modules" } },
            },
          },
        },
      }
    end,
  },

  {
    "Saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      popup = { border = "rounded" },
      completion = { crates = { enabled = true } },
      lsp = { enabled = true, actions = true, completion = true, hover = true },
    },
    config = function(_, opts)
      local crates = require("crates")
      crates.setup(opts)
      local function keys(buf)
        local function map(lhs, fn, desc, mode)
          vim.keymap.set(mode or "n", lhs, fn, { buffer = buf, desc = "Crates: " .. desc })
        end
        map("<leader>lv", crates.show_versions_popup, "Versions")
        map("<leader>lf", crates.show_features_popup, "Features")
        map("<leader>ld", crates.show_dependencies_popup, "Dependencies")
        map("<leader>lu", crates.update_crate, "Update crate", { "n", "x" })
        map("<leader>lU", crates.upgrade_crate, "Upgrade crate (major)", { "n", "x" })
        map("<leader>la", crates.update_all_crates, "Update all")
        map("<leader>lA", crates.upgrade_all_crates, "Upgrade all")
        map("<leader>lH", crates.open_homepage, "Homepage")
        map("<leader>lR", crates.open_repository, "Repository")
        map("<leader>lo", crates.open_documentation, "docs.rs")
        map("<leader>lC", crates.open_crates_io, "crates.io")
      end
      vim.api.nvim_create_autocmd("BufRead", {
        group = vim.api.nvim_create_augroup("CratesKeys", { clear = true }),
        pattern = "Cargo.toml",
        callback = function(ev) keys(ev.buf) end,
      })
      keys(0) -- the Cargo.toml that triggered loading
    end,
  },
}
