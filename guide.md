# Neovim Guide

Open this anytime with `<Space>?`. Press `<Space>` and wait to see every key (which-key).
`<Space>k` shows only the keys for the current buffer (handy in Rust / Cargo.toml / Typst).

Leader = `<Space>`. Neovim 0.12 (`/usr/bin/nvim`, from pacman). Plugins: `<Space>L`. LSPs & tools: `<Space>M`.

## Layout

| Where | What |
|---|---|
| `init.lua` | loads `core/*`, bootstraps lazy.nvim |
| `lua/core/` | options, plain keymaps, autocmds, `:Guide` |
| `lua/plugins/lsp.lua` | every language server (Mason + native `vim.lsp.config`) |
| `lua/plugins/rust.lua` | Rust: rustaceanvim + crates.nvim |
| `lua/plugins/completion.lua` | blink.cmp |
| `lua/plugins/treesitter.lua` | parsers, text objects |
| `lua/plugins/docs.lua` | Typst preview, Markdown rendering (LaTeX: `latex.lua`) |
| `lua/plugins/ui.lua` | snacks, bufferline, which-key, noice, toggles |

## Languages

| Language | LSP | Format on save | Extras |
|---|---|---|---|
| Rust | rust-analyzer (rustaceanvim) | rustfmt | clippy on save, run/test/debug, crates.nvim |
| Python | pyright + ruff | ruff (imports + format) | debugpy, notebooks |
| JS / TS / React | ts_ls + eslint | prettierd | tailwind, emmet, auto tags |
| HTML / CSS | html, cssls, tailwindcss, emmet | prettierd | inline colour swatches |
| C / C++ | clangd (+clang-tidy) | clang-format | codelldb debugger |
| Dart / Flutter | dartls (Flutter SDK) | LSP | |
| Typst | tinymist | typstyle | live preview |
| LaTeX | texlab | | VimTeX + Zathura |
| Markdown | marksman | prettierd | rendered in buffer |
| JSON / YAML / TOML | jsonls, yamlls, taplo | prettierd / taplo | SchemaStore schemas |
| Lua | lua_ls + lazydev | stylua | |
| Bash | bashls (+shellcheck) | shfmt | |
| Prisma | prismals | LSP | |

New language? Add its server name to `servers` in `lsp.lua` (names: `:help lspconfig-all`), restart.

## Moving around

| Key | Action |
|---|---|
| `s` + 2 chars | jump anywhere (flash) |
| `S` | select a treesitter node (flash) |
| `<C-h/j/k/l>` | move between windows |
| `<Tab>` / `<S-Tab>` | next / prev buffer |
| `<Space><Space>` / `<Space>ff` | find file |
| `<Space>fg` / `<Space>fs` | grep the project |
| `<Space>fb` `fo` `fh` `fk` `fr` | buffers, recent, help, keymaps, resume last search |
| `<Space>e` / `-` / `<Space>o` | file tree / Oil (parent dir) / Oil float |
| `]f [f` `]c [c` `]a [a` | next/prev function, class, argument |
| `]] [[` | next/prev use of the symbol under cursor |
| `]d [d` / `]e [e` | next/prev diagnostic / error |
| `]h [h` / `]t [t` / `]j [j` | git hunk / TODO / notebook cell |

## Editing

| Key | Action |
|---|---|
| `gcc` / `gc` + motion | comment line / motion |
| `ys{motion}{char}` `ds{char}` `cs{old}{new}` | add / delete / change surround (visual: `S`) |
| `vaf` `dif` `cic` `via` `vio` | function, class, argument, block (`n`/`l` = next/last: `danf`) |
| `<A-j>` / `<A-k>` | move line(s) |
| `<Space>p` (visual) | paste without overwriting the yank |
| `<Space>sr` / `<Space>sw` | project search & replace / replace word under cursor |
| `<Space>U` | undo tree |
| `<C-s>` | save |

## Code (any LSP)

| Key | Action |
|---|---|
| `K` | hover docs (Rust: docs + actions) |
| `gd` `gD` `gI` `gy` `gR` | definition, declaration, implementation, type, references |
| `<Space>ca` | code action / quick fix |
| `<Space>cr` | rename symbol (live preview) |
| `<Space>cR` | rename file (fixes imports) |
| `<Space>cf` | format |
| `gl` / `<Space>cd` | diagnostic popup for this line |
| `<Space>xx` / `<Space>xX` | all diagnostics / this file (Trouble) |
| `<Space>co` / `<Space>cs` | outline sidebar (Aerial) / symbols (Trouble) |
| `<Space>fy` / `<Space>fY` | jump to symbol (file / workspace) |
| `<Space>ci` | LSP health/info |

Completion (insert mode): `<Tab>`/`<S-Tab>` move, `<CR>` accept, `<C-Space>` open, `<C-e>` close,
`<C-k>` signature help, `<C-b>`/`<C-f>` scroll docs. Snippet fields: `<Tab>` / `<S-Tab>`.

## Rust  (`<Space>l…` in a .rs file)

| Key | Action |
|---|---|
| `<Space>lr` / `lR` | pick something to run (`cargo run`, examples) / re-run last |
| `<Space>lt` / `lT` | pick a test / re-run last |
| `<Space>ld` | debug a target (codelldb; `<Space>db` sets breakpoints) |
| `<Space>le` | explain the error under cursor (`rustc --explain`) |
| `<Space>lD` | full compiler message, as `cargo build` prints it |
| `<Space>lm` | expand the macro under cursor (see what `println!`/`vec!` become) |
| `<Space>lo` | open docs.rs for the item under cursor |
| `<Space>lc` / `lp` | open Cargo.toml / parent module |
| `<Space>lf` | run clippy now |
| `<Space>uh` | toggle inlay type hints |

In `Cargo.toml`: `K` crate info · `<Space>lv` versions · `lf` features · `lu`/`lU` update/upgrade crate · `lo` docs.rs.
Clippy runs on every save and explains *why* code is unidiomatic: read its messages, they teach Rust.

## Typst / LaTeX / Markdown

| Key | Action |
|---|---|
| `<Space>lp` | Typst live preview in the browser (follows the cursor) |
| `<Space>lc` / `<Space>lw` | Typst compile to PDF / watch in a terminal |
| `<Space>lc` `lv` `le` `lt` | LaTeX compile, view in Zathura, errors, TOC |
| `<Space>um` | toggle rendered Markdown |

## Git

| Key | Action |
|---|---|
| `<Space>gg` | LazyGit |
| `<Space>gd` / `gh` / `gq` | diff view / file history / close |
| `<Space>hs` `hr` `hp` `hb` | stage, reset, preview, blame hunk/line |
| `<Space>gc` `gs` `gb` | commits, status, branches (pickers) |
| `<Space>gB` | open the file on GitHub |
| `ih` | "inside hunk" text object |

## Debugging  (`<Space>d…`, or F-keys)

`<F5>` start/continue · `<F10>` over · `<F11>` into · `<F12>` out · `<Space>db` breakpoint ·
`<Space>dB` conditional · `<Space>dC` run to cursor · `<Space>du` UI · `<Space>de` evaluate · `<Space>dt` stop.
C/C++: compile with `-g` first. Rust: `<Space>ld`. Python: uses debugpy automatically.

## Notebooks (`.ipynb` opens as `# %%` Python)

`]j`/`[j` move cells · `<Space>jx` run cell · `<Space>jj` run + next · `<Space>ja` run all ·
`<Space>jb`/`jB` add cell below/above · `<Space>jr` toggle IPython REPL · `aj`/`ij` select cell.

## AI (on demand only)

`<Space>aa` chat · `<Space>ac` inline edit · `<Space>ae` explain selection · `<Space>ap` actions ·
`<Space>ad` add selection to chat. Uses your API key env vars, else local Ollama. `ga` in chat switches model.

## Toggles (`<Space>u…`)

`uh` inlay hints · `ud` diagnostics · `uv` full diagnostics under the line · `uf` format on save ·
`ub` git blame · `uw` wrap · `us` spell · `ul`/`uL` numbers / relative · `uc` conceal ·
`ug` indent guides · `uS` smooth scroll · `uz` zen · `uD` dim.

## Terminal, sessions, misc

`<C-/>` toggle terminal (`<Esc><Esc>` leaves terminal mode) · `<Space>tf` floating terminal ·
`<Space>qs` restore session for this folder · `<Space>ql` last session · `<Space>qq` quit all ·
`<Space>z` zen · `<Space>.` scratch buffer · `<Space>-` / `<Space>|` split · `<Space>bd` close buffer ·
`<Space>bo` close others · `<Space>bp` pin buffer.

## Maintenance

- `:Lazy sync`: update plugins (lazy-lock.json pins versions; commit it).
- `:Mason`: update LSPs/tools. `:TSUpdate`: update parsers.
- `:checkhealth`: diagnose problems. LSP log: `~/.local/state/nvim/lsp.log`.
