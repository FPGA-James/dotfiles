# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Setup

This config targets **Neovim 0.12+** (nightly). Copy to `~/.config/nvim/`, then:

```sh
bash scripts/install.sh   # clone plugins + create sigasi-ls launcher + fetch vhdl_ls's standard libraries
bash scripts/update.sh    # update all plugins later
```

LSP binaries installed separately (printed at end of install.sh):
```sh
npm install -g pyright @imc-trading/svlangserver yaml-language-server
cargo install vhdl_ls taplo-cli --features lsp
# Verible and Sigasi: see README
```

After setup, open Neovim and run `:checkhealth` to verify.

## Architecture

**Entry point:** `init.lua` loads in this order: `options` → `lsp` → `compile` → `colorschemes` → plugins.

**Plugin management:** No lazy-loading framework. All plugins live under `pack/local/opt/<name>/` as plain git clones. Each plugin file calls `vim.cmd.packadd("<name>")` explicitly, then configures the plugin. To add a plugin: clone it into `pack/local/opt/`, create `lua/plugins/<name>.lua`, and `require()` it in `init.lua`.

**LSP:** Uses Neovim 0.11+'s native `vim.lsp.enable()` + `lsp/<server>.lua` discovery (no nvim-lspconfig). Server configs live in `lsp/`. Global capabilities and on-attach keymaps are in `lua/lsp.lua`. When Sigasi attaches, `vhdl_ls` is stopped on that buffer to avoid duplicate completions.

**Compile:** `lua/compile.lua` is a native module (not a packadd plugin) providing Emacs vhdl-mode-style "compile buffer" and lint keybindings for vhdl/verilog/systemverilog buffers, quickfix-integrated. Requires `ghdl`, `iverilog`, and `verible-verilog-lint` on `$PATH` (ghdl/iverilog ship with oss-cad-suite); `vsg` is looked up per-project in `.venv/bin/`, falling back to `$PATH`.

**Plugins structure:**
- `lua/plugins/snacks.lua` — assembles snacks.nvim config from per-module files in `lua/plugins/snacks/*.lua`, each returning a plain table
- `lua/plugins/snacks/picker.lua` — fuzzy picker (Telescope replacement); `gd`/`gD`/`gr`/`gI`/`gt` use picker UI; `<leader>f*` find keymaps, `<leader>g*` git log/diff keymaps (`<leader>gA` for diff, not `gd` — see gitsigns note below)
- `lua/plugins/snacks/explorer.lua` — sidebar file tree (`<leader>e`), replaces netrw
- `lua/plugins/snacks/gh.lua` — GitHub CLI integration (`<leader>gy`/`<leader>gY`), requires `gh` CLI
- `lua/plugins/snacks/gitbrowse.lua` — open current file in browser (`<leader>gO`)
- `lua/plugins/gitsigns.lua` — hunk stage/preview/blame, buffer-local in git-tracked buffers; claims `<leader>gd`/`gD`/`gp`/`gP`/`gb` there, which is why the picker/gh/gitbrowse globals above use different keys
- `lua/plugins/blink-cmp.lua` — async completion engine (replaces native LSP completion); sources: LSP, path, snippets, buffer
- `lua/plugins/conform.lua` — external formatters (black, stylua, verible, prettier); overrides `<leader>lf` to run conform first, LSP as fallback; format-on-save toggled via `<leader>uf`
- `lua/plugins/flash.lua` — 2-3 keystroke jump anywhere (`s`/`S`/`r`/`R`)
- `lua/plugins/obsidian.lua` — Obsidian vault integration (`~/Library/Mobile Documents/iCloud~md~obsidian/Documents/ai_vault`); `<leader>o*` keymaps; `ui.enable = false` since render-markdown.nvim handles in-editor rendering
- `lua/plugins/md-agenda.lua` — markdown task/agenda management, org-agenda-inspired, same vault as above; `<leader>a*` keymaps; requires `rg` on `$PATH`
- `lua/plugins/orgmode.lua` — Org mode clone (`~/org/**/*` agenda files); **disabled** in `init.lua`, superseded by obsidian/md-agenda; ships its own `lsp/org.lua` on runtimepath
- `lua/plugins/org-roam.lua` — org-roam port (`~/org/roam`); **disabled** in `init.lua`, superseded by obsidian/md-agenda; depends on orgmode loading first
- `lua/plugins/render-markdown.lua` — in-editor markdown rendering
- `lua/plugins/which-key.lua` — leader group definitions and UI toggle keymaps
- `lua/plugins/neotest.lua` — pytest test runner (`<leader>T` keymaps, `]t`/`[t` jump)
- `lua/plugins/claude-code.lua` — Claude Code CLI integration (`<leader>C` keymaps)
- `lua/plugins/diffview.lua` — git diff/merge tool
- `lua/plugins/treesitter.lua` — syntax highlighting + text objects
- `lua/plugins/mini-ai.lua` — extended text objects (`a`/`i` motions)
- `lua/plugins/nvim-surround.lua` — surround operations (`ys`/`cs`/`ds`; visual `S`)

**Colorschemes:** All themes are configured in `lua/colorschemes/init.lua`. Change the active theme by editing the `vim.cmd.colorscheme()` call at the bottom of that file.

**Leader key groups** (defined in which-key): `<leader>a` agenda (md-agenda), `<leader>b` buffers, `<leader>c` make/compile, `<leader>C` AI/claude, `<leader>e` explorer, `<leader>f` find/files, `<leader>g` git, `<leader>l` LSP, `<leader>lw` LSP workspace, `<leader>n` notifications, `<leader>o` Obsidian, `<leader>p` profiler, `<leader>t` terminal, `<leader>T` test, `<leader>u` UI toggles, `<leader>w` windows, `<leader>x` diagnostics/quickfix.

## Key keymaps

**Navigation (snacks picker-backed):**
- `gd` / `gD` / `gt` — definition / declaration / type definition (opens picker)
- `gr` — references (picker); `gI` — implementations (picker)
- `<leader>ff` / `<leader><leader>` — find files; `<leader>fg` — live grep; `<leader>fw` — grep word under cursor
- `<leader>fr` — recent files; `<leader>fb` — buffer lines; `<leader>fB` — grep open buffers
- `<leader>fh` — help pages; `<leader>fk` — keymaps; `<leader>fu` — undo history
- `<leader>,` / `<leader><space>` — buffers; `<leader>:` — command history

**Git (snacks picker-backed):**
- `<leader>gc` — git log; `<leader>gf` — git status (files); `<leader>gA` — git diff (all hunks, picker)
- `<leader>gZ` — git stash; `<leader>gL` — git log (current line)
- `<leader>gy` / `<leader>gY` — GitHub log line / pull requests (`snacks/gh.lua`, requires `gh` CLI)
- `<leader>gO` — open current file in browser (`snacks/gitbrowse.lua`)
- Note: these all avoid `<leader>gd`/`gD`/`gp`/`gP`/`gb` — gitsigns claims those buffer-locally in any git-tracked buffer (see below), which would otherwise silently shadow these global bindings.

**Git (gitsigns, buffer-local, git-tracked buffers only):**
- `<leader>gd` / `<leader>gD` — diff this file against index / `~HEAD`
- `<leader>gs` / `<leader>gr` — stage / reset hunk; `<leader>gS` / `<leader>gR` — stage / reset buffer; `<leader>gu` — undo stage hunk
- `<leader>gp` / `<leader>gP` — preview hunk / inline; `<leader>gb` / `<leader>gB` — blame line / buffer
- `<leader>ub` / `<leader>uD` / `<leader>uW` / `<leader>uG` — toggle line blame / deleted lines / word diff / signs

**Flash jump:**
- `s` (n/x/o) — flash jump; `S` (n/o) — treesitter node select
- `r` (o) — remote flash (apply operator at jump target); `R` (o/x) — treesitter remote
- `<C-s>` (c) — toggle flash during `/` search

**LSP (on-attach, from `lua/lsp.lua` unless noted):**
- `<leader>lf` — format buffer/range (conform first, LSP fallback; from `plugins/conform.lua`); `<leader>lh` — toggle inlay hints
- `<leader>ls` / `<leader>lS` — LSP symbols (buffer / workspace; from `plugins/snacks/picker.lua`)
- `<leader>ld` — diagnostics picker (from `plugins/snacks/picker.lua`); `<leader>lq` — diagnostics to loclist
- `[d` / `]d` — prev/next diagnostic (with float)
- `<leader>lwa` / `<leader>lwr` / `<leader>lwl` — add/remove/list workspace folders
- Neovim 0.11 defaults: `K` hover, `grn` rename, `gra` code action, `gri` implementation, `gO` document symbols
- Note: `gd`/`gD`/`gt`/`<leader>lf`/`<leader>ld` are deliberately *not* set in `lua/lsp.lua` even though they're LSP actions — a buffer-local binding there would silently shadow the global ones in `conform.lua`/`snacks/picker.lua` on the same keys, since buffer-local always wins. Keep it that way if adding new on-attach keymaps here.

**Diagnostics / quickfix / loclist:**
- `<leader>xx` / `<leader>xX` — diagnostics picker (buffer / workspace); `<leader>xn` / `<leader>xp` — next/prev diagnostic
- `<leader>xq` / `<leader>xl` — quickfix / location list picker; `<leader>xt` / `<leader>xT` — todo-comments (quickfix / loclist)
- `]q` / `[q` — next/prev quickfix entry; `]l` / `[l` — next/prev loclist entry (from `plugins/which-key.lua`)

**Completion (blink-cmp):**
- `<C-n>` / `<C-p>` — navigate; `<C-y>` — accept; `<C-e>` — cancel

**Compile (vhdl/verilog/systemverilog buffers, from `lua/compile.lua`):**
- `<leader>cc` — single-file check (`ghdl -a --std=08` / `iverilog -t null`), quickfix-jumpable, mirrors Emacs vhdl-mode's `C-c C-c`; always the current buffer's file only
- `<leader>cl` — single-file lint (`vsg -of syntastic` for vhdl, from the project's `.venv` if present, else `$PATH`; `verible-verilog-lint` for verilog/systemverilog)
- `<leader>cm` — run `make` from the nearest Makefile above the current file
- `<leader>cL` — run `make lint` the same way (matches the `lint-vhdl`/`lint-sv` targets in most of these projects' Makefiles)
- `<leader>cs` — run `make sim` the same way (matches the `sim` target in most of these projects' Makefiles)
- `<leader>cd` — run `make doc-html` the same way (matches the `doc-html` target from [hdl-autodoc](https://github.com/FPGA-James/HDLAutoDoc), for projects that vendor it as `third_party/hdl_autodoc/`)

**Obsidian (`<leader>o*`, from `lua/plugins/obsidian.lua`):**
- `<leader>on` — new note; `<leader>of` — find note (quick switch); `<leader>og` — grep vault
- `<leader>od` / `<leader>oD` — daily note (today / yesterday); `<leader>ob` — backlinks; `<leader>ot` — tags
- `<leader>ol` — links in buffer; `<leader>oL` — link selection to new note; `<leader>op` — paste image
- `<leader>or` — rename note; `<leader>oo` — open in Obsidian app; `<leader>oT` — insert template; `<leader>ow` — switch workspace
- `<CR>` — follow/create link (buffer-local, Obsidian-managed markdown buffers only); `<leader>oc` — toggle checkbox; `<leader>oa` — smart action (follow/link), both buffer-local

**Agenda (`<leader>a*`, from `lua/plugins/md-agenda.lua`, org-agenda-inspired, requires `rg`):**
- `<leader>av` — agenda view; `<leader>ad` — agenda dashboard; `<leader>ah` — habit view
- `<leader>ac` / `<leader>ax` — check / cancel task; `<leader>as` / `<leader>au` — schedule task / set deadline
- `<leader>an` — new task below cursor (prompts for title via `vim.ui.input`); `<leader>ai` — new task captured straight to the vault's `00-inbox/scratch.md`
- `<leader>aN` / `<leader>aI` — same as `an`/`ai` but also prompt for a Scheduled date (default: today, blank skips it), added as a `- Scheduled: \`...\`` property line
- Tasks are plain markdown headings matched by `^#+ (TYPE): (.*)` — e.g. `## TODO: Buy milk #groceries` — not `- [ ]` checkboxes; `<leader>an`/`<leader>ai`/`<leader>aN`/`<leader>aI` insert that exact shape
- `CheckTask`/`CancelTask` commands are buffer-local, created only in `filetype=markdown` buffers

**Test (neotest):**
- `<leader>Tr` — run nearest test; `<leader>Tf` — run file; `<leader>Tl` — re-run last
- `<leader>Ts` — summary panel; `<leader>To` — output panel; `<leader>TS` — stop
- `]t` / `[t` — next/prev failed test

**Claude Code:**
- `<leader>Cc` — toggle Claude Code terminal (normal + terminal mode)
- `<leader>CR` — resume last conversation; `<leader>CV` — launch verbose
- `<leader>Cm` / `<leader>CM` — Minuet AI: toggle auto-suggest / manual complete
